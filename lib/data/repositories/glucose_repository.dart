import 'package:drift/drift.dart';
import 'package:mama_health/data/local/database.dart';
import 'package:mama_health/domain/models/glucose_reading.dart';

class GlucoseRepository {
  GlucoseRepository(this._db);

  final AppDatabase _db;

  // ── Streams reactivos ────────────────────────────────────────────────────
  Stream<List<GlucoseReading>> watchAll() => _db.glucoseDao.watchAll();

  Stream<List<GlucoseReading>> watchByDateRange(DateTime from, DateTime to) =>
      _db.glucoseDao.watchByDateRange(
        from.millisecondsSinceEpoch,
        to.millisecondsSinceEpoch,
      );

  // ── Escritura ────────────────────────────────────────────────────────────
  Future<int> insertReading({
    required double value,
    required GlucoseTag tag,
    String notes = '',
  }) {
    // Validación de rango clínico
    if (value < 20 || value > 600) {
      throw ArgumentError('Valor fuera de rango clínico (20–600 mg/dL)');
    }
    return _db.glucoseDao.insertReading(
      GlucoseReadingsCompanion.insert(
        value: value,
        tag: tag.name,
        notes: Value(notes),
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<bool> updateReading(GlucoseReading reading) =>
      _db.glucoseDao.updateReading(reading);

  Future<int> deleteReading(GlucoseReading reading) =>
      _db.glucoseDao.deleteReading(reading);

  // ── Estadísticas ─────────────────────────────────────────────────────────
  Future<WeeklyStats> getWeeklyStats() async {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 7));
    final s = start.millisecondsSinceEpoch;
    final e = now.millisecondsSinceEpoch;

    final avg = await _db.glucoseDao.getAverageInRange(s, e);
    final max = await _db.glucoseDao.getMaxInRange(s, e);
    final min = await _db.glucoseDao.getMinInRange(s, e);

    return WeeklyStats(average: avg, max: max, min: min);
  }

  Future<List<GlucoseReading>> getLatest(int limit) =>
      _db.glucoseDao.getLatest(limit);
}

class WeeklyStats {
  const WeeklyStats({this.average, this.max, this.min});
  final double? average;
  final double? max;
  final double? min;
}