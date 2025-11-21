import 'package:mind_mirror/features/progress/domain/user_progress.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';

class RecommendationEngine {
  /// Recommends scenarios based on user's bias patterns and completion history
  List<Scenario> getRecommendations({
    required List<Scenario> allScenarios,
    required UserProgress progress,
    int limit = 3,
  }) {
    // Score each scenario
    final scoredScenarios = allScenarios.map((scenario) {
      return _ScoredScenario(
        scenario: scenario,
        score: _calculateScore(scenario, progress),
      );
    }).toList();

    // Sort by score (highest first)
    scoredScenarios.sort((a, b) => b.score.compareTo(a.score));

    // Return top N scenarios
    return scoredScenarios
        .take(limit)
        .map((s) => s.scenario)
        .toList();
  }

  double _calculateScore(Scenario scenario, UserProgress progress) {
    double score = 0.0;

    // PRIORITY 1: Incomplete scenarios get highest priority
    if (!progress.completedScenarios.contains(scenario.id)) {
      score += 10.0;
    } else {
      // Completed scenarios get lower score
      score -= 5.0;
    }

    // PRIORITY 2: Scenarios targeting user's weak biases
    final userWeakBiases = _getWeakBiases(progress);
    for (final choice in scenario.choices) {
      for (final biasAssoc in choice.associatedBiases) {
        if (userWeakBiases.contains(biasAssoc.biasId)) {
          score += 5.0 * biasAssoc.strength; // Weight by bias strength
        }
      }
    }

    // PRIORITY 3: Appropriate difficulty progression
    final accuracy = progress.totalScenariosCompleted > 0
        ? progress.correctChoices / progress.totalScenariosCompleted
        : 0.5;

    if (scenario.difficulty == 'easy' && accuracy < 0.5) {
      score += 3.0; // Struggling users get easy scenarios
    } else if (scenario.difficulty == 'medium' && accuracy >= 0.5 && accuracy < 0.75) {
      score += 3.0; // Average users get medium
    } else if (scenario.difficulty == 'hard' && accuracy >= 0.75) {
      score += 3.0; // Advanced users get hard
    }

    // PRIORITY 4: Not recently attempted
    final attemptCount = progress.scenarioAttemptCount[scenario.id] ?? 0;
    if (attemptCount == 0) {
      score += 2.0; // Never attempted
    } else if (attemptCount == 1) {
      score += 1.0; // Attempted once
    } else {
      score -= 1.0; // Attempted multiple times
    }

    return score;
  }

  /// Identifies biases the user struggles with most
  List<String> _getWeakBiases(UserProgress progress) {
    if (progress.biasesDetected.isEmpty) {
      return []; // No data yet
    }

    // Sort biases by frequency (most common = weakest area)
    final sortedBiases = progress.biasesDetected.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Return top 3 most common biases
    return sortedBiases
        .take(3)
        .map((e) => e.key)
        .toList();
  }

  /// Gets reason why a scenario is recommended
  String getRecommendationReason(Scenario scenario, UserProgress progress) {
    if (!progress.completedScenarios.contains(scenario.id)) {
      return 'New scenario for you';
    }

    final weakBiases = _getWeakBiases(progress);
    final scenarioBiases = scenario.choices
        .expand((c) => c.associatedBiases)
        .map((b) => b.biasId)
        .toSet();

    for (final weakBias in weakBiases) {
      if (scenarioBiases.contains(weakBias)) {
        final biasName = _formatBiasName(weakBias);
        return 'Helps with $biasName';
      }
    }

    return 'Recommended for you';
  }

  String _formatBiasName(String biasId) {
    return biasId
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}

class _ScoredScenario {
  final Scenario scenario;
  final double score;

  _ScoredScenario({required this.scenario, required this.score});
}
