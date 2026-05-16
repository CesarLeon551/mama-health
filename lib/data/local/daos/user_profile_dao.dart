import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/user_profile_table.dart';

part 'user_profile_dao.g.dart';

@DriftAccessor(tables: [UserProfile])
class UserProfileDao extends DatabaseAccessor<AppDatabase>
    with _$UserProfileDaoMixin {
  UserProfileDao(super.db);

  /// Stream reactivo del perfil (singleton, id=1)
  Stream<UserProfileData?> watchProfile() =>
      (select(userProfile)..where((t) => t.id.equals(1)))
          .watchSingleOrNull();

  /// Obtener perfil una sola vez
  Future<UserProfileData?> getProfile() =>
      (select(userProfile)..where((t) => t.id.equals(1)))
          .getSingleOrNull();

  /// Crear o actualizar el perfil (upsert)
  Future<int> upsertProfile(UserProfileCompanion entry) =>
      into(userProfile).insertOnConflictUpdate(entry);

  /// Actualizar solo campos específicos
  Future<int> updateFields(UserProfileCompanion partial) =>
      (update(userProfile)..where((t) => t.id.equals(1))).write(partial);

  /// Verificar si el perfil existe
  Future<bool> profileExists() async {
    final profile = await getProfile();
    return profile != null;
  }

  /// Borrar perfil (para tests o reset de app)
  Future<int> deleteProfile() =>
      (delete(userProfile)..where((t) => t.id.equals(1))).go();
}