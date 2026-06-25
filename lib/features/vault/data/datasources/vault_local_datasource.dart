import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/vault_folder_model.dart';

/// Internal app storage only ([getApplicationDocumentsDirectory]).
/// Folders are real directories under [vault]; metadata (names/parents) is JSON.
class VaultLocalDatasource {
  VaultLocalDatasource(this._prefs);

  final SharedPreferences _prefs;

  Future<Directory> _vaultRoot() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/${AppConstants.vaultSubdirectoryName}');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  List<VaultFolderModel> _loadFolderModels() {
    final raw = _prefs.getString(AppConstants.prefKeyFoldersJson);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return [];
    }
    return decoded
        .map((e) => VaultFolderModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _saveFolderModels(List<VaultFolderModel> folders) async {
    await _prefs.setString(
      AppConstants.prefKeyFoldersJson,
      jsonEncode(folders.map((e) => e.toJson()).toList()),
    );
  }

  VaultFolderModel? _findFolder(List<VaultFolderModel> folders, String id) {
    for (final f in folders) {
      if (f.id == id) {
        return f;
      }
    }
    return null;
  }

  /// Chain of folder ids from root to [folderId], e.g. [a, b, c].
  List<String> _folderIdChain(String folderId) {
    final folders = _loadFolderModels();
    final segments = <String>[];
    String? current = folderId;
    while (current != null) {
      final f = _findFolder(folders, current);
      if (f == null) {
        throw StateError('Unknown folder id');
      }
      segments.insert(0, f.id);
      current = f.parentId;
    }
    return segments;
  }

  Future<String> _absoluteFolderPath(String folderId) async {
    final root = await _vaultRoot();
    final chain = _folderIdChain(folderId);
    if (chain.isEmpty) {
      throw ArgumentError('Invalid folder');
    }
    return '${root.path}/${chain.join('/')}';
  }

  Future<Directory> _targetDirectoryForImages(String? folderId) async {
    if (folderId == null) {
      return _vaultRoot();
    }
    return Directory(await _absoluteFolderPath(folderId));
  }

  String _randomFileName() {
    final t = DateTime.now().millisecondsSinceEpoch;
    final r = Random.secure().nextInt(0x7fffffff);
    return '$t$r${AppConstants.encryptedFileExtension}';
  }

  String _newFolderId() {
    final t = DateTime.now().microsecondsSinceEpoch;
    final r = Random.secure().nextInt(0x7fffffff);
    return 'f_${t}_$r';
  }

  String _relativeStorageKey(String? folderId, String fileName) {
    if (folderId == null) {
      return fileName;
    }
    final chain = _folderIdChain(folderId);
    return '${chain.join('/')}/$fileName';
  }

  /// Lists subfolders of [parentId] (null = vault root).
  Future<List<VaultFolderModel>> listFolders(String? parentId) async {
    final all = _loadFolderModels();
    return all.where((f) => f.parentId == parentId).toList();
  }

  Future<String> createFolder(String name, String? parentId) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Folder name is empty');
    }
    final folders = _loadFolderModels();
    if (parentId != null && _findFolder(folders, parentId) == null) {
      throw ArgumentError('Parent folder not found');
    }
    final id = _newFolderId();
    folders.add(VaultFolderModel(id: id, name: trimmed, parentId: parentId));
    await _saveFolderModels(folders);
    final path = await _absoluteFolderPath(id);
    await Directory(path).create(recursive: true);
    return id;
  }

  /// Deletes folder and all descendants (disk + metadata).
  Future<void> deleteFolderTree(String folderId) async {
    final folders = _loadFolderModels();
    if (_findFolder(folders, folderId) == null) {
      return;
    }

    final toRemove = <String>{};
    void collect(String id) {
      toRemove.add(id);
      for (final f in folders.where((x) => x.parentId == id)) {
        collect(f.id);
      }
    }

    collect(folderId);

    final root = await _vaultRoot();
    final abs = await _absoluteFolderPath(folderId);
    final dir = Directory(abs);
    if (dir.path.startsWith(root.path) && await dir.exists()) {
      await dir.delete(recursive: true);
    }

    final kept = folders.where((f) => !toRemove.contains(f.id)).toList();
    await _saveFolderModels(kept);
  }

  /// Lists encrypted file keys in [folderId] (null = vault root, non-recursive).
  Future<List<String>> listImageStorageKeys(String? folderId) async {
    final dir = await _targetDirectoryForImages(folderId);
    if (!await dir.exists()) {
      return [];
    }
    final keys = <String>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) {
        continue;
      }
      if (!entity.path.endsWith(AppConstants.encryptedFileExtension)) {
        continue;
      }
      final name = entity.uri.pathSegments.last;
      keys.add(_relativeStorageKey(folderId, name));
    }
    keys.sort((a, b) => b.compareTo(a));
    return keys;
  }

  /// Persists raw encrypted bytes (IV + ciphertext). Returns storage key.
  Future<String> saveEncryptedPayload(
    Uint8List encryptedBytes,
    String? folderId,
  ) async {
    final dir = await _targetDirectoryForImages(folderId);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    var name = _randomFileName();
    var file = File('${dir.path}/$name');
    while (await file.exists()) {
      name = _randomFileName();
      file = File('${dir.path}/$name');
    }
    await file.writeAsBytes(encryptedBytes, flush: true);
    return _relativeStorageKey(folderId, name);
  }

  Future<Uint8List> readEncryptedPayload(String storageKey) async {
    final root = await _vaultRoot();
    final path = '${root.path}/$storageKey';
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException('Vault file missing', file.path);
    }
    return file.readAsBytes();
  }

  Future<void> deleteEncryptedFile(String storageKey) async {
    final root = await _vaultRoot();
    final file = File('${root.path}/$storageKey');
    if (await file.exists()) {
      await file.delete();
    }
  }

  VaultFolderModel? findFolderById(String id) {
    return _findFolder(_loadFolderModels(), id);
  }
}
