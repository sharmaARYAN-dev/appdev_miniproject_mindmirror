import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';
import 'dart:math';
import 'scenario_attempt.dart';

part 'user_progress.freezed.dart';
part 'user_progress.g.dart';

@freezed
@HiveType(typeId: 2)
class UserProgress with _$UserProgress {
  const factory UserProgress({
    @HiveField(0) required String userId,
    @HiveField(1) required int totalScenariosCompleted,
    @HiveField(2) required int correctChoices,
    @HiveField(3) required Map<String, int> biasesDetected, // biasId -> count
    @HiveField(4) required List<ScenarioAttempt> recentAttempts,
    @HiveField(5) required DateTime lastUpdated,
    @HiveField(6) required List<String> completedScenarios, // Track which scenarios are done
    @HiveField(7) required Map<String, int> scenarioAttemptCount, // scenarioId -> attempt count
    @HiveField(8) required int currentStreak,
    @HiveField(9) required DateTime? lastPlayedDate,
    @HiveField(10) required List<String> unlockedBadges,
    @HiveField(11) required int xp,
    @HiveField(12) required int level,
  }) = _UserProgress;

  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);

  factory UserProgress.initial(String userId) => UserProgress(
        userId: userId,
        totalScenariosCompleted: 0,
        correctChoices: 0,
        biasesDetected: {},
        recentAttempts: [],
        lastUpdated: DateTime.now(),
        completedScenarios: [],
        scenarioAttemptCount: {},
        currentStreak: 0,
        lastPlayedDate: null,
        unlockedBadges: [],
        xp: 0,
        level: 1,
      );

  /// Calculate level from XP using quadratic scaling
  /// Formula: Level = floor(sqrt(XP / 100)) + 1
  /// This makes progression feel more rewarding and balanced
  static int getLevel(int xp) {
    if (xp <= 0) return 1;
    return (sqrt(xp / 100)).floor() + 1;
  }

  /// Calculate XP required for a given level
  /// Inverse formula: XP = (Level - 1)^2 * 100
  static int getXpForLevel(int level) {
    if (level <= 1) return 0;
    return pow((level - 1), 2).toInt() * 100;
  }

  /// Get progress within current level (0.0 to 1.0)
  /// Returns the percentage of XP earned towards next level
  static double getLevelProgress(int xp) {
    final currentLevel = getLevel(xp);
    final currentLevelXp = getXpForLevel(currentLevel);
    final nextLevelXp = getXpForLevel(currentLevel + 1);
    final xpInCurrentLevel = xp - currentLevelXp;
    final xpNeededForNextLevel = nextLevelXp - currentLevelXp;
    
    if (xpNeededForNextLevel == 0) return 1.0;
    return (xpInCurrentLevel / xpNeededForNextLevel).clamp(0.0, 1.0);
  }

  /// Get XP remaining to reach next level
  static int getXpToNextLevel(int xp) {
    final currentLevel = getLevel(xp);
    final nextLevelXp = getXpForLevel(currentLevel + 1);
    return nextLevelXp - xp;
  }
}
