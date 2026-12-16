import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordHashResult {
  final String saltBase64;
  final String hashBase64;

  const PasswordHashResult({
    required this.saltBase64,
    required this.hashBase64,
  });
}

class PasswordHasher {
  // Memory-hard password hashing suitable for local credentials.
  // Kept moderate so it remains responsive on lower-end Android tablets.
  final Argon2id _algorithm = Argon2id(
    memory: 8192,
    parallelism: 1,
    iterations: 2,
    hashLength: 32,
  );

  Future<PasswordHashResult> hashPassword(
    String password,
  ) async {
    final random = Random.secure();
    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    final derived = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final hashBytes = await derived.extractBytes();

    return PasswordHashResult(
      saltBase64: base64Encode(salt),
      hashBase64: base64Encode(hashBytes),
    );
  }

  Future<bool> verifyPassword({
    required String password,
    required String saltBase64,
    required String hashBase64,
  }) async {
    final salt = base64Decode(saltBase64);
    final expected = base64Decode(hashBase64);

    final derived = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final actual = await derived.extractBytes();

    if (actual.length != expected.length) {
      return false;
    }

    var difference = 0;

    for (var i = 0; i < actual.length; i++) {
      difference |= actual[i] ^ expected[i];
    }

    return difference == 0;
  }
}
