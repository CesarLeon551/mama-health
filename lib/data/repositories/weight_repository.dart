import 'package:drift/drift.dart';
import 'package:mama_health/data/local/database.dart';

class WeightRepository {
  WeightRepository(this._db);
  final AppDatabase _db;

  Stream<List<WeightReading>> watchAll() => _db.weightDao.watchAll();

  Future<int> insertReading({
    required double weightKg,
    String notes = '',
  }) {
    if (weightKg < 30 || weightKg > 200) {
      throw ArgumentError('Peso fuera de rango (30–200 kg)');
    }
    return _db.weightDao.insertReading(
      WeightReadingsCompanion.insert(
        weightKg: weightKg,
        notes: Value(notes),
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<bool> updateReading(WeightReading reading) =>
      _db.weightDao.updateReading(reading);

  Future<int> deleteReading(WeightReading reading) =>
      _db.weightDao.deleteReading(reading);

  Future<WeightGainStats> getWeightGainStats() async {
    final all = await _db.weightDao.getLatest(100);
    if (all.isEmpty) return const WeightGainStats();

    final first = await _db.weightDao.getFirst();
    final latest = all.first;

    return WeightGainStats(
      currentWeight: latest.weightKg,
      initialWeight: first?.weightKg,
      totalGain: first != null ? latest.weightKg - first.weightKg : null,
    );
  }
}

class WeightGainStats {
  const WeightGainStats({
    this.currentWeight,
    this.initialWeight,
    this.totalGain,
  });
  final double? currentWeight;
  final double? initialWeight;
  final double? totalGain;
}