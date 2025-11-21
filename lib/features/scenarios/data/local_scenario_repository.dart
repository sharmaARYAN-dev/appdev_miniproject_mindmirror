import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario.dart';
import 'package:mind_mirror/features/scenarios/domain/scenario_repository.dart';

class LocalScenarioRepository implements ScenarioRepository {
  List<Scenario>? _cachedScenarios;

  @override
  Future<List<Scenario>> getAllScenarios() async {
    if (_cachedScenarios != null) {
      return _cachedScenarios!;
    }

    final String jsonString =
        await rootBundle.loadString('assets/data/scenarios.json');
    final List<dynamic> jsonList = json.decode(jsonString);
    _cachedScenarios =
        jsonList.map((json) => Scenario.fromJson(json)).toList();
    return _cachedScenarios!;
  }

  @override
  Future<Scenario?> getScenarioById(String id) async {
    final scenarios = await getAllScenarios();
    try {
      return scenarios.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> saveScenario(Scenario scenario) async {
    // For local repository, we'll just update the cache
    if (_cachedScenarios != null) {
      final index = _cachedScenarios!.indexWhere((s) => s.id == scenario.id);
      if (index != -1) {
        _cachedScenarios![index] = scenario;
      } else {
        _cachedScenarios!.add(scenario);
      }
    }
  }

  @override
  Future<void> deleteScenario(String id) async {
    _cachedScenarios?.removeWhere((s) => s.id == id);
  }

  @override
  Stream<List<Scenario>> watchScenarios() async* {
    yield await getAllScenarios();
  }
}
