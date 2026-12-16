import '../database/app_database.dart';
import '../database/models/local_user.dart';
import '../security/password_hasher.dart';

class LocalAuthService {
  final AppDatabase database;
  final PasswordHasher passwordHasher;

  LocalAuthService({
    required this.database,
    PasswordHasher? passwordHasher,
  }) : passwordHasher =
            passwordHasher ?? PasswordHasher();

  Future<LocalUser> createOwner({
    required String fullName,
    required String username,
    String? email,
    required String password,
  }) async {
    final normalizedUsername =
        username.trim().toLowerCase();

    final normalizedEmail =
        (email ?? '').trim().toLowerCase();

    if (await database.usernameExists(
      normalizedUsername,
    )) {
      throw const AuthException(
        'Ese nombre de usuario ya existe.',
      );
    }

    if (normalizedEmail.isNotEmpty &&
        await database.emailExists(
          normalizedEmail,
        )) {
      throw const AuthException(
        'Ese correo ya está registrado.',
      );
    }

    final result =
        await passwordHasher.hashPassword(
      password,
    );

    return database.createOwnerUser(
      fullName: fullName.trim(),
      username: normalizedUsername,
      email: normalizedEmail.isEmpty
          ? null
          : normalizedEmail,
      passwordSalt: result.saltBase64,
      passwordHash: result.hashBase64,
    );
  }

  Future<LocalUser> login({
    required String identifier,
    required String password,
  }) async {
    final user =
        await database.findUserForLogin(
      identifier.trim().toLowerCase(),
    );

    if (user == null || !user.active) {
      throw const AuthException(
        'Usuario o contraseña incorrectos.',
      );
    }

    final secrets =
        await database.getUserPasswordData(
      user.id,
    );

    if (secrets == null) {
      throw const AuthException(
        'Usuario o contraseña incorrectos.',
      );
    }

    final valid =
        await passwordHasher.verifyPassword(
      password: password,
      saltBase64: secrets.$1,
      hashBase64: secrets.$2,
    );

    if (!valid) {
      throw const AuthException(
        'Usuario o contraseña incorrectos.',
      );
    }

    return user;
  }
}

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}
