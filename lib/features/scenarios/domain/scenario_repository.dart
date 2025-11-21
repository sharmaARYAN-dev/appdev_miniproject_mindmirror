import 'package:mind_mirror/features/scenarios/domain/scenario.dart';

abstract class ScenarioRepository {
  Future<List<Scenario>> getAllScenarios();
  Future<Scenario?> getScenarioById(String id);
  Future<void> saveScenario(Scenario scenario);
  Future<void> deleteScenario(String id);
  Stream<List<Scenario>> watchScenarios();
}
