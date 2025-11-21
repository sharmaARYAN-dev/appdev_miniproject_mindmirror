import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:mind_mirror/features/scenarios/domain/bias.dart';
import 'package:mind_mirror/features/scenarios/domain/bias_repository.dart';

class LocalBiasRepository implements BiasRepository {
  List<Bias>? _cachedBiases;

  @override
  Future<List<Bias>> getAllBiases() async {
    if (_cachedBiases != null) {
      return _cachedBiases!;
    }

    final String jsonString =
        await rootBundle.loadString('assets/data/biases.json');
    final List<dynamic> jsonList = json.decode(jsonString);
    _cachedBiases = jsonList.map((json) => Bias.fromJson(json)).toList();
    return _cachedBiases!;
  }

  @override
  Future<Bias?> getBiasById(String id) async {
    final biases = await getAllBiases();
    try {
      return biases.firstWhere((b) => b.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> saveBias(Bias bias) async {
    if (_cachedBiases != null) {
      final index = _cachedBiases!.indexWhere((b) => b.id == bias.id);
      if (index != -1) {
        _cachedBiases![index] = bias;
      } else {
        _cachedBiases!.add(bias);
      }
    }
  }

  @override
  Future<void> deleteBias(String id) async {
    _cachedBiases?.removeWhere((b) => b.id == id);
  }

  @override
  Stream<List<Bias>> watchBiases() async* {
    yield await getAllBiases();
  }
}
