import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// Tablas
import 'tables/glucose_table.dart';
import 'tables/blood_pressure_table.dart';
import 'tables/weight_table.dart';
import 'tables/food_entry_table.dart';
import 'tables/user_profile_table.dart';

// DAOs — importados pero NO listados en @DriftDatabase(daos:)
// Se instancian manualmente abajo como late final
import 'daos/glucose_dao.dart';
import 'daos/blood_pressure_dao.dart';
import 'daos/weight_dao.dart';
import 'daos/food_entry_dao.dart';
import 'daos/user_profile_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    GlucoseReadings,
    BloodPressureReadings,
    WeightReadings,
    FoodEntries,
    UserProfile,
  ],
  // ✅ NO listamos daos: aquí — los instanciamos manualmente con late final
  // Esto evita conflicto entre getters manuales y los auto-generados
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);            // ← útil para tests con DB en memoria

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // ✅ Error 4 corregido: onCreate es obligatorio
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Ejemplo para versión 2: await m.addColumn(table, column);
        },
      );

  // ✅ Error 1 corregido: getters explícitos, Dart sabe exactamente
  // dónde vive cada DAO sin ambigüedad con código generado
  late final glucoseDao      = GlucoseDao(this);
  late final bloodPressureDao = BloodPressureDao(this);
  late final weightDao       = WeightDao(this);
  late final foodEntryDao    = FoodEntryDao(this);
  late final userProfileDao  = UserProfileDao(this);
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'mama_health.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}