import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Persists password hash only (never plaintext).
class AuthStorageService {
  AuthStorageService(this._prefs);

  final SharedPreferences _prefs;

  String? getPasswordHash() {
    return _prefs.getString(AppConstants.prefKeyPasswordHash);
  }

  Future<void> setPasswordHash(String sha256Hex) async {
    await _prefs.setString(AppConstants.prefKeyPasswordHash, sha256Hex);
  }

  bool get hasPasswordConfigured =>
      (_prefs.getString(AppConstants.prefKeyPasswordHash)?.isNotEmpty ?? false);

  Future<void> clearAllVaultPrefs() async {
    await _prefs.remove(AppConstants.prefKeyPasswordHash);
    await _prefs.remove(AppConstants.prefKeyImageIndex);
    await _prefs.remove(AppConstants.prefKeyFoldersJson);
  }
}
