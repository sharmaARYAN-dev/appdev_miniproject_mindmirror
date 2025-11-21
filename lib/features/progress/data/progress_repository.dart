import 'package:hive_flutter/hive_flutter.dart';
import 'package:mind_mirror/features/progress/domain/scenario_attempt.dart';
import 'package:mind_mirror/features/progress/domain/user_progress.dart';

class ProgressRepository {
  static const String _boxName = 'progress';

  Future<Box<UserProgress>> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<UserProgress>(_boxName);
    }
    return Hive.box<UserProgress>(_boxName);
  }

  Future<UserProgress> getUserProgress(String userId) async {
    final box = await _getBox();
    return box.get(userId, defaultValue: UserProgress.initial(userId))!;
  }

  Future<void> saveProgress(UserProgress progress) async {
    final box = await _getBox();
    await box.put(progress.userId, progress);
  }

  Future<void> recordAttempt({
    required String userId,
    required ScenarioAttempt attempt,
  }) async {
    final box = await _getBox();
    final existing = await getUserProgress(userId);

    // Update bias detection count
    final updatedBiases = Map<String, int>.from(existing.biasesDetected);
    for (final bias in attempt.detectedBiases) {
      updatedBiases[bias] = (updatedBiases[bias] ?? 0) + 1;
    }

    // Update recent attempts (keep last 10)
    final updatedAttempts = [attempt, ...existing.recentAttempts].take(10).toList();

    // Track completed scenarios
    final updatedCompleted = Set<String>.from(existing.completedScenarios);
    if (attempt.wasCorrect) {
      updatedCompleted.add(attempt.scenarioId);
    }

    // Track attempt counts
    final updatedAttemptCount = Map<String, int>.from(existing.scenarioAttemptCount);
    updatedAttemptCount[attempt.scenarioId] = (updatedAttemptCount[attempt.scenarioId] ?? 0) + 1;

    // Calculate streak
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int newStreak = existing.currentStreak;
    
    if (existing.lastPlayedDate == null) {
      // First time playing
      newStreak = 1;
    } else {
      final lastPlayed = DateTime(
        existing.lastPlayedDate!.year,
        existing.lastPlayedDate!.month,
        existing.lastPlayedDate!.day,
      );
      
      if (lastPlayed.isAtSameMomentAs(today)) {
        // Same day, keep streak
        newStreak = existing.currentStreak;
      } else if (lastPlayed.isAtSameMomentAs(today.subtract(const Duration(days: 1)))) {
        // Yesterday, increment streak
        newStreak = existing.currentStreak + 1;
      } else {
        // Streak broken, reset to 1
        newStreak = 1;
      }
    }

    // Check for badge unlocks
    final updatedBadges = List<String>.from(existing.unlockedBadges);
    if (!updatedBadges.contains('first_win') && attempt.wasCorrect) {
      updatedBadges.add('first_win');
    }
    if (!updatedBadges.contains('streak_3') && newStreak >= 3) {
      updatedBadges.add('streak_3');
    }
    if (!updatedBadges.contains('streak_7') && newStreak >= 7) {
      updatedBadges.add('streak_7');
    }
    if (!updatedBadges.contains('scenario_master') && updatedCompleted.length >= 10) {
      updatedBadges.add('scenario_master');
    }

    // Calculate XP and Level
    // Base XP: 10 for completion
    // Bonus XP: 20 for correct answer
    // Streak Bonus: 5 * streak (capped at 50)
    int xpEarned = 10;
    if (attempt.wasCorrect) {
      xpEarned += 20;
    }
    xpEarned += (newStreak * 5).clamp(0, 50);

    int newXp = existing.xp + xpEarned;
    
    // Use quadratic level calculation from UserProgress
    int newLevel = UserProgress.getLevel(newXp);

    final updated = UserProgress(
      userId: userId,
      totalScenariosCompleted: existing.totalScenariosCompleted + 1,
      correctChoices: existing.correctChoices + (attempt.wasCorrect ? 1 : 0),
      biasesDetected: updatedBiases,
      recentAttempts: updatedAttempts,
      lastUpdated: DateTime.now(),
      completedScenarios: updatedCompleted.toList(),
      scenarioAttemptCount: updatedAttemptCount,
      currentStreak: newStreak,
      lastPlayedDate: now,
      unlockedBadges: updatedBadges,
      xp: newXp,
      level: newLevel,
    );

    await box.put(userId, updated);
  }

  Stream<UserProgress> watchProgress(String userId) async* {
    final box = await _getBox();
    yield box.get(userId, defaultValue: UserProgress.initial(userId))!;
    
    await for (final _ in box.watch(key: userId)) {
      yield box.get(userId, defaultValue: UserProgress.initial(userId))!;
    }
  }
}
