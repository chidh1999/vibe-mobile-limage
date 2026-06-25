/// Application-wide constants (English identifiers for code).
class AppConstants {
  AppConstants._();

  static const String vaultSubdirectoryName = 'vault';
  static const String encryptedFileExtension = '.dat';

  static const String prefKeyPasswordHash = 'vault_password_hash_sha256';
  static const String prefKeyImageIndex = 'vault_image_index_json';
  static const String prefKeyFoldersJson = 'vault_folders_json';

  /// Used only when no password hash exists yet (fresh install). Not shown in UI.
  static const String defaultVaultPassword = 'chidh@0511';
}
