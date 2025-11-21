import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

final authNotifierProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

class AuthNotifier extends StateNotifier<User?> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(null) {
    // Listen to auth state changes
    _repository.authStateChanges().listen((user) {
      state = user;
    });
  }

  Future<void> signIn() async {
    final user = await _repository.signInWithGoogle();
    state = user;
  }

  Future<void> signInWithEmail(String email, String password) async {
    final user = await _repository.signInWithEmailAndPassword(email, password);
    state = user;
  }

  Future<void> signUpWithEmail(String email, String password) async {
    final user = await _repository.createUserWithEmailAndPassword(email, password);
    state = user;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = null;
  }
}
