import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Password hashing for storage (SHA-256 hex string).
class PasswordHasher {
  PasswordHasher._();

  static String hashPassword(String password) {
    final digest = sha256.convert(utf8.encode(password));
    return digest.toString();
  }

  static bool verify(String password, String storedHashHex) {
    return hashPassword(password) == storedHashHex;
  }
}
