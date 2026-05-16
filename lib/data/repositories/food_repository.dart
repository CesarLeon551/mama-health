import 'package:drift/drift.dart';
import 'package:mama_health/data/local/database.dart';

enum FoodCategory {
  breakfast('Desayuno', '🌅'),
  lunch('Almuerzo', '☀️'),
  dinner('Cena', '🌙'),
  snack('Colación', '🍎');

  const FoodCategory(this.displayName, this.emoji);
  final String displayName;
  final String emoji;
}

enum CarbsLevel {
  low('Bajo', '🟢'),
  medium('Medio', '🟡'),
  high('Alto', '🔴');

  const CarbsLevel(this.displayName, this.emoji);
  final String displayName;
  final String emoji;
}

class FoodRepository {
  FoodRepository(this._db);
  final AppDatabase _db;

  Stream<List<FoodEntry>> watchAll() => _db.foodEntryDao.watchAll();
  Stream<List<FoodEntry>> watchToday() => _db.foodEntryDao.watchToday();
  Stream<List<FoodEntry>> watchByDateRange(DateTime from, DateTime to) =>
      _db.foodEntryDao.watchByDateRange(
        from.millisecondsSinceEpoch,
        to.millisecondsSinceEpoch,
      );

  Future<int> insertEntry({
    required String description,
    required FoodCategory category,
    CarbsLevel carbsLevel = CarbsLevel.medium,
  }) {
    if (description.trim().isEmpty) {
      throw ArgumentError('La descripción no puede estar vacía');
    }
    return _db.foodEntryDao.insertEntry(
      FoodEntriesCompanion.insert(
        description: description.trim(),
        category: category.name.toUpperCase(),
        carbsLevel: Value(carbsLevel.name.toUpperCase()),
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<bool> updateEntry(FoodEntry entry) =>
      _db.foodEntryDao.updateEntry(entry);

  Future<int> deleteEntry(FoodEntry entry) =>
      _db.foodEntryDao.deleteEntry(entry);
}