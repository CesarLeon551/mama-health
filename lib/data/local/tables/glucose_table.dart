import 'package:drift/drift.dart';

/// Tabla de lecturas de glucosa.
/// Drift genera el código SQL automáticamente desde esta clase.
class GlucoseReadings extends Table {
  IntColumn get id       => integer().autoIncrement()();
  RealColumn get value   => real()();          // mg/dL
  TextColumn get tag     => text()();          // GlucoseTag name
  TextColumn get notes   => text().withDefault(const Constant(''))();
  IntColumn  get timestamp => integer()();     // millisecondsSinceEpoch
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
}