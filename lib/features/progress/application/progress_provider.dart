import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_mirror/features/progress/data/progress_repository.dart';
import 'package:mind_mirror/features/progress/domain/user_progress.dart';
import 'package:mind_mirror/features/auth/application/auth_notifier.dart';

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository();
});

final userProgressProvider = StreamProvider<UserProgress>((ref) {
  final user = ref.watch(authNotifierProvider);
  final repository = ref.watch(progressRepositoryProvider);
  
  // Use 'guest' user ID when not authenticated (offline mode)
  final userId = user?.uid ?? 'guest';
  
  return repository.watchProgress(userId);
});
