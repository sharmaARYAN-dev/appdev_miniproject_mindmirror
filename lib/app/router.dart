import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_mirror/features/bias_library/presentation/bias_detail_screen.dart';
import 'package:mind_mirror/features/bias_library/presentation/bias_library_screen.dart';
import 'package:mind_mirror/features/home/presentation/home_screen.dart';
import 'package:mind_mirror/features/scenarios/domain/choice.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';
import 'package:mind_mirror/features/scenarios/presentation/result_screen.dart';
import 'package:mind_mirror/features/scenarios/presentation/scenario_screen.dart';

import 'package:mind_mirror/features/auth/presentation/login_screen.dart';
import 'package:mind_mirror/features/daily_challenge/presentation/daily_challenge_screen.dart';
import 'package:mind_mirror/features/auth/application/auth_notifier.dart';
import 'package:mind_mirror/features/settings/presentation/settings_screen.dart';
import 'package:mind_mirror/features/profile/presentation/profile_screen.dart';
import 'package:mind_mirror/features/progress/presentation/progress_screen.dart';
import 'package:mind_mirror/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mind_mirror/features/scenarios/presentation/flashcards_screen.dart';
import 'package:mind_mirror/core/providers/theme_provider.dart';

// Placeholder screens for features not yet implemented
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Coming soon...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      // Allow access to all routes - app works offline
      // Auth is optional for cloud sync features
      final isLoggingIn = state.uri.toString() == '/auth';
      final isLoggedIn = authState != null;
      
      // Check for onboarding
      final settingsBox = ref.read(settingsBoxProvider).value;
      final hasSeenOnboarding = settingsBox?.get('hasSeenOnboarding', defaultValue: false) ?? false;
      
      if (!hasSeenOnboarding && !isLoggingIn) return '/onboarding';

      // If logged in and trying to access auth screen, redirect to home
      if (isLoggedIn && isLoggingIn) return '/home';
      
      // Allow all other routes without authentication
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/scenario/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ScenarioScreen(scenarioId: id);
        },
        routes: [
          GoRoute(
            path: 'result',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>;
              return ResultScreen(
                scenario: extra['scenario'] as Scenario,
                choice: extra['choice'] as Choice,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/daily-challenge',
        builder: (context, state) => const DailyChallengeScreen(),
      ),
      GoRoute(
        path: '/biases',
        builder: (context, state) => const BiasLibraryScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return BiasDetailScreen(biasId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/progress',
        builder: (context, state) => const ProgressScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/flashcards',
        builder: (context, state) => const FlashcardsScreen(),
      ),
    ],
  );
});

