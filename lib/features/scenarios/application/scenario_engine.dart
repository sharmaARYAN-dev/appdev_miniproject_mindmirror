import 'package:mind_mirror/features/scenarios/domain/bias.dart';
import 'package:mind_mirror/features/scenarios/domain/choice.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';

class ScenarioResult {
  final Scenario scenario;
  final Choice selectedChoice;
  final List<BiasDetection> detectedBiases;

  ScenarioResult({
    required this.scenario,
    required this.selectedChoice,
    required this.detectedBiases,
  });
}

class BiasDetection {
  final Bias bias;
  final double strength;

  BiasDetection({
    required this.bias,
    required this.strength,
  });
}

class ScenarioEngine {
  Future<ScenarioResult> evaluateChoice({
    required Scenario scenario,
    required Choice choice,
    required List<Bias> allBiases,
  }) async {
    final detectedBiases = <BiasDetection>[];

    for (final association in choice.associatedBiases) {
      final bias = allBiases.firstWhere(
        (b) => b.id == association.biasId,
        orElse: () => throw Exception('Bias not found: ${association.biasId}'),
      );

      detectedBiases.add(
        BiasDetection(
          bias: bias,
          strength: association.strength,
        ),
      );
    }

    // Sort by strength (highest first)
    detectedBiases.sort((a, b) => b.strength.compareTo(a.strength));

    return ScenarioResult(
      scenario: scenario,
      selectedChoice: choice,
      detectedBiases: detectedBiases,
    );
  }

  bool isRationalChoice(Choice choice) {
    return choice.associatedBiases.isEmpty;
  }
}
