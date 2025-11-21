import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_session.freezed.dart';
part 'user_session.g.dart';

@freezed
class UserSession with _$UserSession {
  const factory UserSession({
    required String id,
    required String userId,
    required String scenarioId,
    required String selectedChoiceId,
    required List<String> detectedBiasIds,
    required DateTime timestamp,
    String? notes,
  }) = _UserSession;

  factory UserSession.fromJson(Map<String, dynamic> json) =>
      _$UserSessionFromJson(json);
}
