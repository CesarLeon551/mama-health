import 'package:drift/drift.dart';

class BloodPressureReadings extends Table {
  IntColumn get id         => integer().autoIncrement()();
  IntColumn get systolic   => integer()();      // mmHg
  IntColumn get diastolic  => integer()();      // mmHg
  IntColumn get heartRate  => integer().nullable()(); // bpm
  TextColumn get arm       => text().withDefault(const Constant('LEFT'))();
  TextColumn get notes     => text().withDefault(const Constant(''))();
  IntColumn  get timestamp => integer()();
  BoolColumn get isSynced  => boolean().withDefault(const Constant(false))();
}