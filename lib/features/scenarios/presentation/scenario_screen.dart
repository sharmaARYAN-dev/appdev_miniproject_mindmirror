import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_mirror/core/constants/app_colors.dart';
import 'package:mind_mirror/core/widgets/app_card.dart';
import 'package:mind_mirror/features/scenarios/application/providers.dart';
import 'package:mind_mirror/features/scenarios/domain/choice.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';

class ScenarioScreen extends ConsumerStatefulWidget {
  final String scenarioId;

  const ScenarioScreen({super.key, required this.scenarioId});

  @override
  ConsumerState<ScenarioScreen> createState() => _ScenarioScreenState();
}

class _ScenarioScreenState extends ConsumerState<ScenarioScreen> {
  Choice? _selectedChoice;

  @override
  Widget build(BuildContext context) {
    final scenarioAsync = ref.watch(scenarioByIdProvider(widget.scenarioId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scenario'),
      ),
      body: scenarioAsync.when(
        data: (scenario) {
          if (scenario == null) {
            return const Center(child: Text('Scenario not found'));
          }
          return _buildScenarioContent(context, scenario);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildScenarioContent(BuildContext context, Scenario scenario) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            scenario.title,
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          if (scenario.difficulty != null)
            Chip(
              label: Text(scenario.difficulty!.toUpperCase()),
              backgroundColor: AppColors.primaryLight,
              labelStyle: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'Context',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            scenario.context,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 32),
          Text(
            'What would you do?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          ...scenario.choices.map((choice) => _buildChoiceCard(choice)),
          const SizedBox(height: 24),
          if (_selectedChoice != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _submitChoice(context, scenario),
                child: const Text('Submit Answer'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChoiceCard(Choice choice) {
    final isSelected = _selectedChoice?.id == choice.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () {
          setState(() {
            _selectedChoice = choice;
          });
        },
        child: Row(
          children: [
            Radio<String>(
              value: choice.id,
              groupValue: _selectedChoice?.id,
              onChanged: (value) {
                setState(() {
                  _selectedChoice = choice;
                });
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                choice.text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitChoice(BuildContext context, Scenario scenario) {
    if (_selectedChoice == null) return;

    context.push(
      '/scenario/${scenario.id}/result',
      extra: {
        'scenario': scenario,
        'choice': _selectedChoice,
      },
    );
  }
}
