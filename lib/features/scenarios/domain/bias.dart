import 'package:freezed_annotation/freezed_annotation.dart';

part 'bias.freezed.dart';
part 'bias.g.dart';

@freezed
class Bias with _$Bias {
  const factory Bias({
    required String id,
    required String name,
    required String shortDescription,
    required String detailedDescription,
    required List<String> tags,
    String? example,
    String? triggers,
    String? howToCounter,
  }) = _Bias;

  factory Bias.fromJson(Map<String, dynamic> json) => _$BiasFromJson(json);
}
