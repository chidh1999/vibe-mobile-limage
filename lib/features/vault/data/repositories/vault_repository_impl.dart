import 'dart:typed_data';

import '../../../../core/utils/encryption_service.dart';
import '../../domain/entities/vault_folder_entity.dart';
import '../../domain/entities/vault_image_entity.dart';
import '../../domain/repositories/vault_repository.dart';
import '../datasources/vault_local_datasource.dart';

class VaultRepositoryImpl implements VaultRepository {
  VaultRepositoryImpl(this._datasource, this._encryption);

  final VaultLocalDatasource _datasource;
  final EncryptionService _encryption;

  @override
  Future<VaultFolderEntity?> getFolder(String id) async {
    final m = _datasource.findFolderById(id);
    return m?.toEntity();
  }

  @override
  Future<List<VaultFolderEntity>> getFolders(String? parentId) async {
    final rows = await _datasource.listFolders(parentId);
    return rows.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<VaultImageEntity>> getImages(String? folderId) async {
    final keys = await _datasource.listImageStorageKeys(folderId);
    return keys.map((k) => VaultImageEntity(id: k)).toList();
  }

  @override
  Future<void> importImageBytes(Uint8List imageBytes, String? folderId) async {
    if (!_encryption.hasSessionKey) {
      throw StateError('Vault is locked');
    }
    final encrypted = _encryption.encryptBytes(imageBytes);
    await _datasource.saveEncryptedPayload(encrypted, folderId);
  }

  @override
  Future<void> deleteImage(String storageKey) async {
    await _datasource.deleteEncryptedFile(storageKey);
  }

  @override
  Future<Uint8List> getDecryptedImageBytes(String storageKey) async {
    if (!_encryption.hasSessionKey) {
      throw StateError('Vault is locked');
    }
    final raw = await _datasource.readEncryptedPayload(storageKey);
    return _encryption.decryptBytes(raw);
  }

  @override
  Future<String> createFolder(String name, String? parentId) async {
    return _datasource.createFolder(name, parentId);
  }

  @override
  Future<void> deleteFolder(String folderId) async {
    await _datasource.deleteFolderTree(folderId);
  }
}
