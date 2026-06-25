import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

/// AES-256-CBC with random IV per file. IV is stored as a 16-byte prefix.
/// Session key is derived from the user password (SHA-256 → 32-byte key).
class EncryptionService {
  EncryptionService();

  static const int _ivLength = 16;

  Key? _sessionKey;

  bool get hasSessionKey => _sessionKey != null;

  void setSessionKeyFromPassword(String password) {
    final digest = sha256.convert(utf8.encode(password));
    _sessionKey = Key(Uint8List.fromList(digest.bytes));
  }

  void clearSession() {
    _sessionKey = null;
  }

  Key get _requireKey {
    final key = _sessionKey;
    if (key == null) {
      throw StateError('Encryption session not initialized');
    }
    return key;
  }

  /// Returns [IV (16 bytes)] + ciphertext (PKCS7 padded).
  Uint8List encryptBytes(Uint8List plainBytes) {
    final key = _requireKey;
    final random = Random.secure();
    final ivBytes = Uint8List.fromList(
      List<int>.generate(_ivLength, (_) => random.nextInt(256)),
    );
    final iv = IV(ivBytes);
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encryptBytes(plainBytes, iv: iv);
    final cipherBytes = encrypted.bytes;
    final out = Uint8List(_ivLength + cipherBytes.length);
    out.setAll(0, ivBytes);
    out.setAll(_ivLength, cipherBytes);
    return out;
  }

  Uint8List decryptBytes(Uint8List fileBytes) {
    if (fileBytes.length <= _ivLength) {
      throw FormatException('Invalid encrypted payload');
    }
    final key = _requireKey;
    final iv = IV(Uint8List.sublistView(fileBytes, 0, _ivLength));
    final cipher = Encrypted(
      Uint8List.sublistView(fileBytes, _ivLength),
    );
    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    return Uint8List.fromList(encrypter.decryptBytes(cipher, iv: iv));
  }
}
