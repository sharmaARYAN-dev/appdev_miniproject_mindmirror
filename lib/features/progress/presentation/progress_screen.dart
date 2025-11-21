import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_mirror/core/constants/app_colors.dart';
import 'package:mind_mirror/features/progress/application/progress_provider.dart';
import 'package:intl/intl.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(userProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Insights'),
      ),
      body: progressAsync.when(
        data: (progress) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Statistics',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              _buildStatsCards(context, progress),
              const SizedBox(height: 32),
              Text(
                'Bias Detection',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              _buildBiasChart(context, progress),
              const SizedBox(height: 32),
              Text(
                'Recent Activity',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              _buildRecentActivity(context, progress),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error loading progress: $error'),
        ),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, dynamic progress) {
    final totalScenarios = progress.totalScenariosCompleted ?? 0;
    final correctChoices = progress.correctChoices ?? 0;
    
    final accuracy = totalScenarios > 0
        ? (correctChoices / totalScenarios * 100)
        : 0.0;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Scenarios',
            totalScenarios.toString(),
            Icons.psychology_outlined,
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            context,
            'Accuracy',
            '${accuracy.toStringAsFixed(0)}%',
            Icons.check_circle_outline,
            AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBiasChart(BuildContext context, dynamic progress) {
    final biasesDetected = progress.biasesDetected ?? {};
    
    if (biasesDetected.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Text(
              'Complete scenarios to see bias detection stats',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final sortedBiases = biasesDetected.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topBiases = sortedBiases.take(5).toList();
    
    if (topBiases.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Text(
              'No bias data available yet',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Most Common Biases',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: topBiases.first.value.toDouble() * 1.2,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= topBiases.length) {
                            return const SizedBox();
                          }
                          final biasId = topBiases[value.toInt()].key;
                          final shortName = _getBiasShortName(biasId);
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              shortName,
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: Theme.of(context).textTheme.bodySmall,
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: topBiases.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.value.toDouble(),
                          color: AppColors.primary,
                          width: 20,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, dynamic progress) {
    final recentAttempts = progress.recentAttempts ?? [];
    
    if (recentAttempts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Text(
              'No activity yet. Start completing scenarios!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Column(
      children: (recentAttempts as List).take(10).map((attempt) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: attempt.wasCorrect
                  ? AppColors.success.withOpacity(0.2)
                  : AppColors.error.withOpacity(0.2),
              child: Icon(
                attempt.wasCorrect ? Icons.check : Icons.close,
                color: attempt.wasCorrect ? AppColors.success : AppColors.error,
              ),
            ),
            title: Text(
              attempt.scenarioId.replaceAll('_', ' ').toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            subtitle: Text(
              DateFormat('MMM d, y - h:mm a').format(attempt.completedAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: attempt.detectedBiases.isNotEmpty
                ? Chip(
                    label: Text(
                      '${attempt.detectedBiases.length} bias${attempt.detectedBiases.length > 1 ? 'es' : ''}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    padding: EdgeInsets.zero,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }

  String _getBiasShortName(String biasId) {
    final words = biasId.split('_');
    if (words.length == 1) {
      return words[0].substring(0, words[0].length > 8 ? 8 : words[0].length);
    }
    return words.map((w) => w[0].toUpperCase()).join();
  }
}
