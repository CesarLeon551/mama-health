import 'package:drift/drift.dart';
import 'package:mama_health/data/local/database.dart';

class BloodPressureRepository {
  BloodPressureRepository(this._db);
  final AppDatabase _db;

  Stream<List<BloodPressureReading>> watchAll() =>
      _db.bloodPressureDao.watchAll();

  Stream<List<BloodPressureReading>> watchByDateRange(
          DateTime from, DateTime to) =>
      _db.bloodPressureDao.watchByDateRange(
        from.millisecondsSinceEpoch,
        to.millisecondsSinceEpoch,
      );

  Future<int> insertReading({
    required int systolic,
    required int diastolic,
    int? heartRate,
    String arm = 'LEFT',
    String notes = '',
  }) {
    // Validaciones clínicas
    if (systolic < 50 || systolic > 300) {
      throw ArgumentError('Sistólica fuera de rango clínico (50–300 mmHg)');
    }
    if (diastolic < 30 || diastolic > 200) {
      throw ArgumentError('Diastólica fuera de rango clínico (30–200 mmHg)');
    }
    if (diastolic >= systolic) {
      throw ArgumentError(
          'La diastólica no puede ser mayor o igual a la sistólica');
    }
    if (heartRate != null && (heartRate < 30 || heartRate > 250)) {
      throw ArgumentError('Frecuencia cardíaca fuera de rango (30–250 bpm)');
    }

    return _db.bloodPressureDao.insertReading(
      BloodPressureReadingsCompanion.insert(
        systolic: systolic,
        diastolic: diastolic,
        heartRate: Value(heartRate),
        arm: Value(arm),
        notes: Value(notes),
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<bool> updateReading(BloodPressureReading reading) =>
      _db.bloodPressureDao.updateReading(reading);

  Future<int> deleteReading(BloodPressureReading reading) =>
      _db.bloodPressureDao.deleteReading(reading);

  Future<List<BloodPressureReading>> getLatest(int limit) =>
      _db.bloodPressureDao.getLatest(limit);
}