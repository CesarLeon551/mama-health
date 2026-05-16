import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/blood_pressure_table.dart';

part 'blood_pressure_dao.g.dart';

@DriftAccessor(tables: [BloodPressureReadings])
class BloodPressureDao extends DatabaseAccessor<AppDatabase>
    with _$BloodPressureDaoMixin {
  BloodPressureDao(super.db);

  Stream<List<BloodPressureReading>> watchAll() =>
      (select(bloodPressureReadings)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  Stream<List<BloodPressureReading>> watchByDateRange(int start, int end) =>
      (select(bloodPressureReadings)
            ..where((t) => t.timestamp.isBetweenValues(start, end))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  Future<List<BloodPressureReading>> getLatest(int limit) =>
      (select(bloodPressureReadings)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();

  Future<int> insertReading(BloodPressureReadingsCompanion entry) =>
      into(bloodPressureReadings).insert(entry);

  Future<bool> updateReading(BloodPressureReading reading) =>
      update(bloodPressureReadings).replace(reading);

  Future<int> deleteReading(BloodPressureReading reading) =>
      delete(bloodPressureReadings).delete(reading);

  Future<List<BloodPressureReading>> getUnsynced() =>
      (select(bloodPressureReadings)
            ..where((t) => t.isSynced.equals(false)))
          .get();

  Future<void> markSynced(int id) =>
      (update(bloodPressureReadings)..where((t) => t.id.equals(id)))
          .write(
            const BloodPressureReadingsCompanion(isSynced: Value(true)),
          );
}