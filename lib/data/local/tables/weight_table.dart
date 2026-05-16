import 'package:drift/drift.dart';

class WeightReadings extends Table {
  IntColumn get id        => integer().autoIncrement()();
  RealColumn get weightKg => real()();
  TextColumn get notes    => text().withDefault(const Constant(''))();
  IntColumn  get timestamp => integer()();
}