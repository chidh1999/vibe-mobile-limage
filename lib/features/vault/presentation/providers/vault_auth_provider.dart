import 'package:flutter/foundation.dart';

import '../../../../core/services/auth_storage_service.dart';
import '../../../../core/utils/encryption_service.dart';
import '../../../../core/utils/password_hasher.dart';

class VaultAuthProvider extends ChangeNotifier {
  VaultAuthProvider({
    required AuthStorageService authStorage,
    required EncryptionService encryption,
  })  : _authStorage = authStorage,
        _encryption = encryption;

  final AuthStorageService _authStorage;
  final EncryptionService _encryption;

  bool get hasPasswordConfigured => _authStorage.hasPasswordConfigured;

  bool get isUnlocked => _encryption.hasSessionKey;

  Future<void> registerPassword(String password, String confirm) async {
    if (password.length < 4) {
      throw ArgumentError('Password must be at least 4 characters');
    }
    if (password != confirm) {
      throw ArgumentError('Passwords do not match');
    }
    final hash = PasswordHasher.hashPassword(password);
    await _authStorage.setPasswordHash(hash);
    _encryption.setSessionKeyFromPassword(password);
    notifyListeners();
  }

  Future<bool> unlock(String password) async {
    final stored = _authStorage.getPasswordHash();
    if (stored == null || stored.isEmpty) {
      return false;
    }
    if (!PasswordHasher.verify(password, stored)) {
      return false;
    }
    _encryption.setSessionKeyFromPassword(password);
    notifyListeners();
    return true;
  }

  void lock() {
    _encryption.clearSession();
    notifyListeners();
  }
}
