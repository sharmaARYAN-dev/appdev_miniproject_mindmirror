import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mind_mirror/features/scenarios/domain/choice.dart';

part 'scenario.freezed.dart';
part 'scenario.g.dart';

@freezed
class Scenario with _$Scenario {
  const factory Scenario({
    required String id,
    required String title,
    required String description,
    required String context,
    required List<Choice> choices,
    @Default([]) List<String> tags,
    String? difficulty,
  }) = _Scenario;

  factory Scenario.fromJson(Map<String, dynamic> json) =>
      _$ScenarioFromJson(json);
}
