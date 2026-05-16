import 'package:drift/drift.dart';

class UserProfile extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get name => text()();
  IntColumn  get pregnancyStartDate => integer()(); // timestamp
  TextColumn get doctorName  => text().withDefault(const Constant(''))();
  TextColumn get doctorPhone => text().withDefault(const Constant(''))();
  RealColumn get targetGlucoseFasting   => real().withDefault(const Constant(95.0))();
  RealColumn get targetGlucosePostMeal  => real().withDefault(const Constant(120.0))();
  IntColumn  get targetSystolicMax  => integer().withDefault(const Constant(140))();
  IntColumn  get targetDiastolicMax => integer().withDefault(const Constant(90))();

  @override
  Set<Column> get primaryKey => {id};
}