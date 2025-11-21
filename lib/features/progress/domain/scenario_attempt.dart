import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'scenario_attempt.freezed.dart';
part 'scenario_attempt.g.dart';

@freezed
@HiveType(typeId: 1)
class ScenarioAttempt with _$ScenarioAttempt {
  const factory ScenarioAttempt({
    @HiveField(0) required String id,
    @HiveField(1) required String scenarioId,
    @HiveField(2) required String choiceId,
    @HiveField(3) required List<String> detectedBiases,
    @HiveField(4) required bool wasCorrect,
    @HiveField(5) required DateTime completedAt,
  }) = _ScenarioAttempt;

  factory ScenarioAttempt.fromJson(Map<String, dynamic> json) =>
      _$ScenarioAttemptFromJson(json);
}
