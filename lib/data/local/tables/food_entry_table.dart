import 'package:drift/drift.dart';

class FoodEntries extends Table {
  IntColumn get id          => integer().autoIncrement()();
  TextColumn get description => text()();
  TextColumn get category    => text()(); // BREAKFAST, LUNCH, DINNER, SNACK
  TextColumn get carbsLevel  => text().withDefault(const Constant('MEDIUM'))();
  IntColumn  get timestamp   => integer()();
}