import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_mirror/core/constants/app_colors.dart';
import 'package:mind_mirror/core/widgets/app_card.dart';
import 'package:mind_mirror/features/scenarios/application/providers.dart';

class BiasDetailScreen extends ConsumerWidget {
  final String biasId;

  const BiasDetailScreen({super.key, required this.biasId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final biasAsync = ref.watch(biasByIdProvider(biasId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bias Detail'),
      ),
      body: biasAsync.when(
        data: (bias) {
          if (bias == null) {
            return const Center(child: Text('Bias not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bias.name,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                if (bias.tags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: bias.tags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        backgroundColor: AppColors.primaryLight,
                        labelStyle: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 24),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        bias.detailedDescription,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                if (bias.example != null) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb_outline,
                                color: AppColors.secondary),
                            const SizedBox(width: 8),
                            Text(
                              'Example',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          bias.example!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
                if (bias.triggers != null) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning_amber,
                                color: AppColors.warning),
                            const SizedBox(width: 8),
                            Text(
                              'Common Triggers',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          bias.triggers!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
                if (bias.howToCounter != null) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.shield_outlined,
                                color: AppColors.success),
                            const SizedBox(width: 8),
                            Text(
                              'How to Counter',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          bias.howToCounter!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
