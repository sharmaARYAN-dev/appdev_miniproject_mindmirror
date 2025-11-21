import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_mirror/features/scenarios/data/local_bias_repository.dart';
import 'package:mind_mirror/features/scenarios/data/local_scenario_repository.dart';
import 'package:mind_mirror/features/scenarios/domain/bias_repository.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario_repository.dart';

// Repository Providers
final scenarioRepositoryProvider = Provider<ScenarioRepository>((ref) {
  return LocalScenarioRepository();
});

final biasRepositoryProvider = Provider<BiasRepository>((ref) {
  return LocalBiasRepository();
});

// Data Providers
final scenariosProvider = FutureProvider((ref) async {
  final repository = ref.watch(scenarioRepositoryProvider);
  return repository.getAllScenarios();
});

final biasesProvider = FutureProvider((ref) async {
  final repository = ref.watch(biasRepositoryProvider);
  return repository.getAllBiases();
});

final scenarioByIdProvider =
    FutureProvider.family((ref, String id) async {
  final repository = ref.watch(scenarioRepositoryProvider);
  return repository.getScenarioById(id);
});

final biasByIdProvider = FutureProvider.family((ref, String id) async {
  final repository = ref.watch(biasRepositoryProvider);
  return repository.getBiasById(id);
});
