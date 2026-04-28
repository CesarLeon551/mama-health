import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/glucose_table.dart';

part 'glucose_dao.g.dart';

@DriftAccessor(tables: [GlucoseReadings])
class GlucoseDao extends DatabaseAccessor<AppDatabase>
    with _$GlucoseDaoMixin {
  GlucoseDao(super.db);

  /// Stream reactivo: la UI se actualiza automáticamente
  Stream<List<GlucoseReading>> watchAll() =>
      (select(glucoseReadings)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  Stream<List<GlucoseReading>> watchByDateRange(int start, int end) =>
      (select(glucoseReadings)
            ..where((t) => t.timestamp.isBetweenValues(start, end))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  Future<List<GlucoseReading>> getLatest(int limit) =>
      (select(glucoseReadings)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();

  Future<int> insertReading(GlucoseReadingsCompanion entry) =>
      into(glucoseReadings).insert(entry);

  Future<bool> updateReading(GlucoseReading reading) =>
      update(glucoseReadings).replace(reading);

  Future<int> deleteReading(GlucoseReading reading) =>
      delete(glucoseReadings).delete(reading);

  Future<double?> getAverageInRange(int start, int end) async {
    final query = customSelect(
      'SELECT AVG(value) as avg FROM glucose_readings '
      'WHERE timestamp BETWEEN ? AND ?',
      variables: [Variable.withInt(start), Variable.withInt(end)],
      readsFrom: {glucoseReadings},
    );
    final result = await query.getSingleOrNull();
    return result?.read<double?>('avg');
  }

  Future<double?> getMaxInRange(int start, int end) async {
    final query = customSelect(
      'SELECT MAX(value) as max FROM glucose_readings '
      'WHERE timestamp BETWEEN ? AND ?',
      variables: [Variable.withInt(start), Variable.withInt(end)],
      readsFrom: {glucoseReadings},
    );
    final result = await query.getSingleOrNull();
    return result?.read<double?>('max');
  }

  Future<double?> getMinInRange(int start, int end) async {
    final query = customSelect(
      'SELECT MIN(value) as min FROM glucose_readings '
      'WHERE timestamp BETWEEN ? AND ?',
      variables: [Variable.withInt(start), Variable.withInt(end)],
      readsFrom: {glucoseReadings},
    );
    final result = await query.getSingleOrNull();
    return result?.read<double?>('min');
  }

  Future<List<GlucoseReading>> getUnsynced() =>
      (select(glucoseReadings)
            ..where((t) => t.isSynced.equals(false)))
          .get();

  Future<void> markSynced(int id) =>
      (update(glucoseReadings)..where((t) => t.id.equals(id)))
          .write(const GlucoseReadingsCompanion(isSynced: Value(true)));
}