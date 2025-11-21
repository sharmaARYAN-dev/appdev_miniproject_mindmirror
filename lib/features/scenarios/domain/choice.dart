import 'package:freezed_annotation/freezed_annotation.dart';

part 'choice.freezed.dart';
part 'choice.g.dart';

@freezed
class BiasAssociation with _$BiasAssociation {
  const factory BiasAssociation({
    required String biasId,
    required double strength, // 0.0 to 1.0
  }) = _BiasAssociation;

  factory BiasAssociation.fromJson(Map<String, dynamic> json) =>
      _$BiasAssociationFromJson(json);
}

@freezed
class Choice with _$Choice {
  const factory Choice({
    required String id,
    required String text,
    required List<BiasAssociation> associatedBiases,
    required String rationale,
  }) = _Choice;

  factory Choice.fromJson(Map<String, dynamic> json) => _$ChoiceFromJson(json);
}
