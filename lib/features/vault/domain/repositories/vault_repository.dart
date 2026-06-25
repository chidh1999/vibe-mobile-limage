import 'dart:typed_data';

import '../entities/vault_folder_entity.dart';
import '../entities/vault_image_entity.dart';

abstract class VaultRepository {
  Future<VaultFolderEntity?> getFolder(String id);

  Future<List<VaultFolderEntity>> getFolders(String? parentId);

  Future<List<VaultImageEntity>> getImages(String? folderId);

  Future<void> importImageBytes(Uint8List imageBytes, String? folderId);

  Future<void> deleteImage(String storageKey);

  Future<Uint8List> getDecryptedImageBytes(String storageKey);

  Future<String> createFolder(String name, String? parentId);

  Future<void> deleteFolder(String folderId);
}
