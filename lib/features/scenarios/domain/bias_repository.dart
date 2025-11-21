import 'package:mind_mirror/features/scenarios/domain/bias.dart';

abstract class BiasRepository {
  Future<List<Bias>> getAllBiases();
  Future<Bias?> getBiasById(String id);
  Future<void> saveBias(Bias bias);
  Future<void> deleteBias(String id);
  Stream<List<Bias>> watchBiases();
}
