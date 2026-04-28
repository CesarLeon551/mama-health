import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/food_entry_table.dart';

part 'food_entry_dao.g.dart';

@DriftAccessor(tables: [FoodEntries])
class FoodEntryDao extends DatabaseAccessor<AppDatabase>
    with _$FoodEntryDaoMixin {
  FoodEntryDao(super.db);

  /// Stream reactivo de todas las entradas, más recientes primero
  Stream<List<FoodEntry>> watchAll() =>
      (select(foodEntries)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  /// Entradas de hoy
  Stream<List<FoodEntry>> watchToday() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day)
        .millisecondsSinceEpoch;
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59)
        .millisecondsSinceEpoch;
    return watchByDateRange(startOfDay, endOfDay);
  }

  /// Entradas por rango de fechas
  Stream<List<FoodEntry>> watchByDateRange(int start, int end) =>
      (select(foodEntries)
            ..where((t) => t.timestamp.isBetweenValues(start, end))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  /// Entradas por categoría (BREAKFAST, LUNCH, etc.)
  Stream<List<FoodEntry>> watchByCategory(String category) =>
      (select(foodEntries)
            ..where((t) => t.category.equals(category))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  Future<List<FoodEntry>> getLatest(int limit) =>
      (select(foodEntries)
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();

  Future<int> insertEntry(FoodEntriesCompanion entry) =>
      into(foodEntries).insert(entry);

  Future<bool> updateEntry(FoodEntry entry) =>
      update(foodEntries).replace(entry);

  Future<int> deleteEntry(FoodEntry entry) =>
      delete(foodEntries).delete(entry);

  /// Buscar entradas por descripción (para historial de alimentos)
  Stream<List<FoodEntry>> searchByDescription(String query) =>
      (select(foodEntries)
            ..where((t) => t.description.like('%$query%'))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
          .watch();

  /// Contar entradas de alta carga glucémica en los últimos 7 días
  Future<int> countHighCarbsLastWeek() async {
    final start = DateTime.now()
        .subtract(const Duration(days: 7))
        .millisecondsSinceEpoch;
    final query = customSelect(
      'SELECT COUNT(*) as count FROM food_entries '
      'WHERE carbs_level = ? AND timestamp >= ?',
      variables: [
        Variable.withString('HIGH'),
        Variable.withInt(start),
      ],
      readsFrom: {foodEntries},
    );
    final result = await query.getSingleOrNull();
    return result?.read<int>('count') ?? 0;
  }
}