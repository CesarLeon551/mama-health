import 'package:drift/drift.dart';
import 'package:mama_health/data/local/database.dart';

class ProfileRepository {
  ProfileRepository(this._db);
  final AppDatabase _db;

  Stream<UserProfileData?> watchProfile() =>
      _db.userProfileDao.watchProfile();

  Future<UserProfileData?> getProfile() =>
      _db.userProfileDao.getProfile();

  Future<bool> profileExists() => _db.userProfileDao.profileExists();

  Future<void> saveProfile({
    required String name,
    required DateTime pregnancyStartDate,
    String doctorName = '',
    String doctorPhone = '',
    double targetGlucoseFasting = 95.0,
    double targetGlucosePostMeal = 120.0,
    int targetSystolicMax = 140,
    int targetDiastolicMax = 90,
  }) {
    return _db.userProfileDao.upsertProfile(
      UserProfileCompanion(
        id: const Value(1),
        name: Value(name),
        pregnancyStartDate:
            Value(pregnancyStartDate.millisecondsSinceEpoch),
        doctorName: Value(doctorName),
        doctorPhone: Value(doctorPhone),
        targetGlucoseFasting: Value(targetGlucoseFasting),
        targetGlucosePostMeal: Value(targetGlucosePostMeal),
        targetSystolicMax: Value(targetSystolicMax),
        targetDiastolicMax: Value(targetDiastolicMax),
      ),
    );
  }

  int calculatePregnancyWeek(int startTimestamp) {
    final start = DateTime.fromMillisecondsSinceEpoch(startTimestamp);
    return DateTime.now().difference(start).inDays ~/ 7;
  }
}