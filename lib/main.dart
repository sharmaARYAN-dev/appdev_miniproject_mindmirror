import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Will be added later
import 'package:hive_flutter/hive_flutter.dart';
import 'features/progress/domain/user_progress.dart';
import 'features/progress/domain/scenario_attempt.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Ignore duplicate app initialization error
    debugPrint('Firebase initialization error: $e');
  }

  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters
  Hive.registerAdapter(UserProgressAdapter());
  Hive.registerAdapter(ScenarioAttemptAdapter());

  runApp(
    const ProviderScope(
      child: MindMirrorApp(),
    ),
  );
}
