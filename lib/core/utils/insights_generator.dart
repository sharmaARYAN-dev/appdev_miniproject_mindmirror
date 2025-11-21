import 'package:mind_mirror/features/progress/domain/user_progress.dart';

class InsightsGenerator {
  /// Generates personalized insights based on user progress
  List<String> generateInsights(UserProgress progress) {
    final insights = <String>[];

    // Insight 1: Bias tendency
    if (progress.biasesDetected.isNotEmpty) {
      final topBias = _getTopBias(progress);
      if (topBias != null) {
        final biasName = _formatBiasName(topBias);
        insights.add('You tend to fall for $biasName');
      }
    }

    // Insight 2: Accuracy trend
    if (progress.totalScenariosCompleted >= 3) {
      final accuracy = (progress.correctChoices / progress.totalScenariosCompleted * 100).round();
      if (accuracy >= 75) {
        insights.add('Great job! ${accuracy}% accuracy 🎯');
      } else if (accuracy >= 50) {
        insights.add('You\'re improving! ${accuracy}% accuracy');
      } else {
        insights.add('Keep practicing! ${accuracy}% accuracy');
      }
    }

    // Insight 3: Progress milestone
    if (progress.completedScenarios.length >= 5) {
      insights.add('${progress.completedScenarios.length} scenarios completed! 🌟');
    } else if (progress.totalScenariosCompleted >= 10) {
      insights.add('${progress.totalScenariosCompleted} attempts made!');
    }

    // Insight 4: Weak area suggestion
    if (progress.biasesDetected.length >= 2) {
      final weakBiases = _getWeakBiases(progress);
      if (weakBiases.isNotEmpty) {
        final biasName = _formatBiasName(weakBiases.first);
        insights.add('Focus on countering $biasName');
      }
    }

    // Default insight for new users
    if (insights.isEmpty) {
      insights.add('Start your journey to better decision-making!');
    }

    return insights.take(3).toList(); // Return top 3 insights
  }

  /// Gets detailed analysis of user's bias patterns
  Map<String, dynamic> getBiasAnalysis(UserProgress progress) {
    if (progress.biasesDetected.isEmpty) {
      return {
        'hasData': false,
        'message': 'Complete more scenarios to see your bias patterns',
      };
    }

    final total = progress.biasesDetected.values.reduce((a, b) => a + b);
    final biasPercentages = <String, double>{};

    for (final entry in progress.biasesDetected.entries) {
      biasPercentages[entry.key] = (entry.value / total * 100);
    }

    // Sort by percentage
    final sortedBiases = biasPercentages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'hasData': true,
      'topBias': sortedBiases.first.key,
      'topBiasPercentage': sortedBiases.first.value.round(),
      'biasPercentages': Map.fromEntries(sortedBiases),
      'totalDetections': total,
    };
  }

  /// Gets actionable recommendations
  List<String> getActionableRecommendations(UserProgress progress) {
    final recommendations = <String>[];

    // Based on accuracy
    final accuracy = progress.totalScenariosCompleted > 0
        ? progress.correctChoices / progress.totalScenariosCompleted
        : 0.0;

    if (accuracy < 0.5) {
      recommendations.add('Take time to read each scenario carefully');
      recommendations.add('Review the bias library to learn more');
    } else if (accuracy < 0.75) {
      recommendations.add('Try harder scenarios to challenge yourself');
      recommendations.add('Focus on your weak areas');
    } else {
      recommendations.add('You\'re doing great! Keep it up');
      recommendations.add('Help others learn about cognitive biases');
    }

    // Based on completion
    if (progress.completedScenarios.length < 5) {
      recommendations.add('Complete more scenarios to unlock insights');
    }

    return recommendations.take(2).toList();
  }

  String? _getTopBias(UserProgress progress) {
    if (progress.biasesDetected.isEmpty) return null;

    final sorted = progress.biasesDetected.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.first.key;
  }

  List<String> _getWeakBiases(UserProgress progress) {
    final sorted = progress.biasesDetected.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(3).map((e) => e.key).toList();
  }

  String _formatBiasName(String biasId) {
    return biasId
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
