import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/weight_table.dart';

part 'weight_dao.g.dart';

@DriftAccessor(tables: [WeightReadings])
class WeightDao extends DatabaseAccessor<AppDatabase>
    with _$WeightDaoMixin {
  WeightDao(super.db);

  /// Stream reactivo de todas las lecturas de peso, más recientes primero
  Stream<List<WeightReading>> watchAll() =>
      (select(weightReadings)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  /// Últimas N lecturas
  Future<List<WeightReading>> getLatest(int limit) =>
      (select(weightReadings)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();

  /// Lecturas en rango de fechas para gráfica de peso
  Stream<List<WeightReading>> watchByDateRange(int start, int end) =>
      (select(weightReadings)
            ..where((t) => t.timestamp.isBetweenValues(start, end))
            ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
          .watch();

  Future<int> insertReading(WeightReadingsCompanion entry) =>
      into(weightReadings).insert(entry);

  Future<bool> updateReading(WeightReading reading) =>
      update(weightReadings).replace(reading);

  Future<int> deleteReading(WeightReading reading) =>
      delete(weightReadings).delete(reading);

  /// Primer peso registrado (para calcular ganancia de peso)
  Future<WeightReading?> getFirst() async {
    final results = await (select(weightReadings)
          ..orderBy([(t) => OrderingTerm.asc(t.timestamp)])
          ..limit(1))
        .get();
    return results.firstOrNull;
  }

  /// Promedio en rango para estadísticas
  Future<double?> getAverageInRange(int start, int end) async {
    final query = customSelect(
      'SELECT AVG(weight_kg) as avg FROM weight_readings '
      'WHERE timestamp BETWEEN ? AND ?',
      variables: [Variable.withInt(start), Variable.withInt(end)],
      readsFrom: {weightReadings},
    );
    final result = await query.getSingleOrNull();
    return result?.read<double?>('avg');
  }
}