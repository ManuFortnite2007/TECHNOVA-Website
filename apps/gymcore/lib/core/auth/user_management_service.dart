import '../database/app_database.dart';
import '../database/models/local_user.dart';
import '../security/password_hasher.dart';
import 'app_permissions.dart';
import 'permission_service.dart';

class UserManagementService {
  final AppDatabase database;
  final LocalUser actor;
  final PermissionService permissionService;
  final PasswordHasher passwordHasher;

  UserManagementService({
    required this.database,
    required this.actor,
    PermissionService? permissionService,
    PasswordHasher? passwordHasher,
  })  : permissionService =
            permissionService ?? PermissionService(database: database),
        passwordHasher = passwordHasher ?? PasswordHasher();

  Future<void> _requireManageUsers() async {
    if (actor.role == GymCoreRole.owner) {
      return;
    }

    final permissions = await permissionService.forUser(actor);
    if (!permissions.contains(AppPermissions.usersManage.key)) {
      throw const UserManagementException(
        'Tu cuenta no tiene permiso para administrar usuarios.',
      );
    }
  }

  Future<void> _validateAssignablePermissions(
    Set<String> requested,
  ) async {
    if (actor.role == GymCoreRole.owner) {
      return;
    }

    final actorPermissions = await permissionService.forUser(actor);
    final extra = requested.difference(actorPermissions);

    if (extra.isNotEmpty) {
      throw const UserManagementException(
        'No puedes otorgar permisos que tu propia cuenta no tiene.',
      );
    }
  }

  Future<List<LocalUser>> listUsers() async {
    await _requireManageUsers();
    return database.getUsers();
  }

  Future<Set<String>> permissionsFor(LocalUser user) async {
    await _requireManageUsers();

    if (user.id == actor.id && actor.role != GymCoreRole.owner) {
      throw const UserManagementException(
        'Por seguridad, no puedes modificar tus propios permisos desde esta sección.',
      );
    }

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

  Future<LocalUser> createEmployee({
    required String fullName,
    required String username,
    String? email,
    required String password,
    required String role,
    required Set<String> permissions,
  }) async {
    await _requireManageUsers();
    await _validateAssignablePermissions(permissions);

    if (role == GymCoreRole.owner) {
      throw const UserManagementException(
        'El rol OWNER está reservado para el propietario principal.',
      );
    }

    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = (email ?? '').trim().toLowerCase();

    if (await database.usernameExists(normalizedUsername)) {
      throw const UserManagementException(
        'Ese nombre de usuario ya existe.',
      );
    }

    if (normalizedEmail.isNotEmpty &&
        await database.emailExists(normalizedEmail)) {
      throw const UserManagementException(
        'Ese correo ya está registrado.',
      );
    }

    final passwordData = await passwordHasher.hashPassword(password);

    return database.createStaffUser(
      fullName: fullName.trim(),
      username: normalizedUsername,
      email: normalizedEmail.isEmpty ? null : normalizedEmail,
      passwordSalt: passwordData.saltBase64,
      passwordHash: passwordData.hashBase64,
      role: role,
      permissions: permissions,
    );
  }

  Future<void> updateEmployee({
    required LocalUser user,
    required String fullName,
    required String username,
    String? email,
    required String role,
    required bool active,
    required Set<String> permissions,
  }) async {
    await _requireManageUsers();
    await _validateAssignablePermissions(permissions);

    if (user.role == GymCoreRole.owner) {
      throw const UserManagementException(
        'La cuenta propietaria está protegida.',
      );
    }

    if (user.id == actor.id && !active) {
      throw const UserManagementException(
        'No puedes desactivar tu propia cuenta.',
      );
    }

    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = (email ?? '').trim().toLowerCase();

    if (await database.usernameExistsForOtherUser(
      normalizedUsername,
      user.id,
    )) {
      throw const UserManagementException(
        'Ese nombre de usuario ya existe.',
      );
    }

    if (normalizedEmail.isNotEmpty &&
        await database.emailExistsForOtherUser(
          normalizedEmail,
          user.id,
        )) {
      throw const UserManagementException(
        'Ese correo ya está registrado.',
      );
    }

    await database.updateStaffUser(
      userId: user.id,
      fullName: fullName.trim(),
      username: normalizedUsername,
      email: normalizedEmail.isEmpty ? null : normalizedEmail,
      role: role,
      active: active,
      permissions: permissions,
    );
  }

  Future<void> resetPassword({
    required LocalUser user,
    required String newPassword,
  }) async {
    await _requireManageUsers();

    if (user.role == GymCoreRole.owner &&
        actor.role != GymCoreRole.owner) {
      throw const UserManagementException(
        'Solo el propietario puede cambiar la contraseña de la cuenta propietaria.',
      );
    }

    final passwordData = await passwordHasher.hashPassword(newPassword);

    await database.updateUserPassword(
      userId: user.id,
      passwordSalt: passwordData.saltBase64,
      passwordHash: passwordData.hashBase64,
    );
  }
}

class UserManagementException implements Exception {
  final String message;

  const UserManagementException(this.message);

  @override
  String toString() => message;
}
