// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_mirror/core/constants/app_colors.dart';
import 'package:mind_mirror/core/widgets/app_card.dart';
import 'package:mind_mirror/features/scenarios/application/providers.dart';
import 'package:mind_mirror/features/scenarios/application/scenario_engine.dart';
import 'package:mind_mirror/features/scenarios/domain/choice.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';
import 'package:mind_mirror/features/progress/application/progress_provider.dart';
import 'package:mind_mirror/features/progress/domain/scenario_attempt.dart';
import 'package:mind_mirror/features/auth/application/auth_notifier.dart';
import 'package:uuid/uuid.dart';
import 'package:mind_mirror/core/data/quotes_data.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mind_mirror/core/services/share_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final Scenario scenario;
  final Choice choice;

  const ResultScreen({
    super.key,
    required this.scenario,
    required this.choice,
  });

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  late final Map<String, String> _quoteData;
  bool _hasRecordedAttempt = false;

  @override
  void initState() {
    super.initState();
    _quoteData = QuotesData.getQuoteData();
    
    // Record attempt once when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasRecordedAttempt) {
        _recordAttempt();
        _hasRecordedAttempt = true;
      }
    });
  }

  void _recordAttempt() async {
    final biasesAsync = ref.read(biasesProvider);
    final user = ref.read(authNotifierProvider);
    final userId = user?.uid ?? 'guest';
    
    biasesAsync.whenData((biases) async {
      final engine = ScenarioEngine();
      final result = await engine.evaluateChoice(
        scenario: widget.scenario,
        choice: widget.choice,
        allBiases: biases,
      );
      
      final isRational = engine.isRationalChoice(widget.choice);
      final repository = ref.read(progressRepositoryProvider);
      
      final attempt = ScenarioAttempt(
        id: const Uuid().v4(),
        scenarioId: widget.scenario.id,
        choiceId: widget.choice.id,
        detectedBiases: result.detectedBiases.map((d) => d.bias.id).toList(),
        wasCorrect: isRational,
        completedAt: DateTime.now(),
      );
      
      repository.recordAttempt(
        userId: userId,
        attempt: attempt,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final biasesAsync = ref.watch(biasesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareResult(context),
            tooltip: 'Share Result',
          ),
        ],
      ),
      body: biasesAsync.when(
        data: (biases) {
          final engine = ScenarioEngine();
          final result = engine.evaluateChoice(
            scenario: widget.scenario,
            choice: widget.choice,
            allBiases: biases,
          );

          return FutureBuilder<ScenarioResult>(
            future: result,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final scenarioResult = snapshot.data!;
              final isRational = engine.isRationalChoice(widget.choice);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, isRational),
                    const SizedBox(height: 24),
                    _buildYourChoice(context, scenarioResult),
                    const SizedBox(height: 24),
                    if (scenarioResult.detectedBiases.isNotEmpty)
                      _buildDetectedBiases(context, scenarioResult),
                    if (scenarioResult.detectedBiases.isEmpty)
                      _buildRationalChoice(context),
                    const SizedBox(height: 24),
                    _buildQuoteCard(context),
                    const SizedBox(height: 32),
                    _buildActions(context),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isRational) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isRational ? AppColors.success : AppColors.warning,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            isRational ? 'RATIONAL CHOICE' : 'BIAS DETECTED',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ).animate().fadeIn().scale(),
        const SizedBox(height: 16),
        Text(
          isRational
              ? 'Great decision-making!'
              : 'Let\'s explore your decision',
          style: Theme.of(context).textTheme.displaySmall,
        ).animate().fadeIn(delay: 200.ms).slideX(),
      ],
    );
  }

  Widget _buildYourChoice(BuildContext context, ScenarioResult result) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Choice',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            result.selectedChoice.text,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Text(
            'Rationale',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(
            result.selectedChoice.rationale,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildDetectedBiases(BuildContext context, ScenarioResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cognitive Biases Detected',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        ...result.detectedBiases.map((detection) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          detection.bias.name,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      _buildStrengthIndicator(detection.strength),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    detection.bias.shortDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (detection.bias.howToCounter != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'How to counter this bias',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            detection.bias.howToCounter!,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRationalChoice(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Excellent!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'You made a rational, unbiased decision. You evaluated the information objectively and chose the most logical option.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthIndicator(double strength) {
    final percentage = (strength * 100).toInt();
    Color color;
    if (strength >= 0.8) {
      color = AppColors.error;
    } else if (strength >= 0.5) {
      color = AppColors.warning;
    } else {
      color = AppColors.textTertiary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$percentage%',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildQuoteCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.format_quote, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Wisdom',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _quoteData['quote']!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '— ${_quoteData['author']}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final scenariosAsync = ref.watch(scenariosProvider);
    final progressAsync = ref.watch(userProgressProvider);

    return Column(
      children: [
        // Next Scenario Button (if available)
        scenariosAsync.when(
          data: (scenarios) {
            return progressAsync.when(
              data: (progress) {
                // Find next uncompleted scenario
                final nextScenario = scenarios.firstWhere(
                  (s) => s.id != widget.scenario.id && !progress.completedScenarios.contains(s.id),
                  orElse: () => Scenario(
                    id: 'none',
                    title: '',
                    description: '',
                    context: '',
                    choices: [],
                  ),
                );

                if (nextScenario.id == 'none') return const SizedBox.shrink();

                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Use pushReplacement to avoid building up a huge stack
                          context.pushReplacement('/scenario/${nextScenario.id}');
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Next Scenario'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                    const SizedBox(height: 16),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _shareResult(context),
                icon: const Icon(Icons.share),
                label: const Text('Share'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _challengeFriend(context),
                icon: const Icon(Icons.people_outline),
                label: const Text('Challenge'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Back to Home'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => context.go('/biases'),
            child: const Text('Explore Bias Library'),
          ),
        ),
      ],
    );
  }

  void _shareResult(BuildContext context) {
    // Calculate XP (simplified for sharing)
    final engine = ScenarioEngine();
    final isRational = engine.isRationalChoice(widget.choice);
    final xp = isRational ? 30 : 10; // Base 10 + 20 bonus

    ShareService().shareResult(
      scenarioTitle: widget.scenario.title,
      wasCorrect: isRational,
      xpEarned: xp,
    );
  }

  void _challengeFriend(BuildContext context) {
    ShareService().challengeFriend(
      scenarioTitle: widget.scenario.title,
      scenarioId: widget.scenario.id,
    );
  }
}
