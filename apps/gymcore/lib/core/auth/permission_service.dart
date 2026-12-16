import '../database/app_database.dart';
import '../database/models/local_user.dart';
import 'app_permissions.dart';

class PermissionService {
  final AppDatabase database;

  const PermissionService({
    required this.database,
  });

  Future<Set<String>> forUser(LocalUser user) async {
    if (user.role == GymCoreRole.owner) {
      return AppPermissions.allKeys;
    }

    final configured =
        await database.hasStoredPermissionConfiguration(user.id);

    if (!configured) {
      return GymCoreRole.defaultPermissions(user.role);
    }

    return database.getUserPermissions(user.id);
  }
}
