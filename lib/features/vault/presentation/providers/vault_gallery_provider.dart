import 'package:flutter/foundation.dart';

import '../../domain/entities/vault_folder_entity.dart';
import '../../domain/entities/vault_image_entity.dart';
import '../../domain/repositories/vault_repository.dart';
import '../../domain/usecases/create_folder_usecase.dart';
import '../../domain/usecases/delete_folder_usecase.dart';
import '../../domain/usecases/delete_image_usecase.dart';
import '../../domain/usecases/get_folders_usecase.dart';
import '../../domain/usecases/get_images_usecase.dart';

class VaultGalleryProvider extends ChangeNotifier {
  VaultGalleryProvider({
    required GetFoldersUseCase getFolders,
    required GetImagesUseCase getImages,
    required DeleteImageUseCase deleteImage,
    required CreateFolderUseCase createFolder,
    required DeleteFolderUseCase deleteFolder,
    required VaultRepository repository,
  })  : _getFolders = getFolders,
        _getImages = getImages,
        _deleteImage = deleteImage,
        _createFolder = createFolder,
        _deleteFolder = deleteFolder,
        _repository = repository;

  final GetFoldersUseCase _getFolders;
  final GetImagesUseCase _getImages;
  final DeleteImageUseCase _deleteImage;
  final CreateFolderUseCase _createFolder;
  final DeleteFolderUseCase _deleteFolder;
  final VaultRepository _repository;

  String? _currentFolderId;
  List<VaultFolderEntity> _folders = [];
  List<VaultImageEntity> _images = [];
  bool _loading = false;
  String? _error;
  String? _currentFolderName;

  String? get currentFolderId => _currentFolderId;

  bool get isAtRoot => _currentFolderId == null;

  String get appBarTitle =>
      _currentFolderId == null ? 'Vault' : (_currentFolderName ?? 'Folder');

  List<VaultFolderEntity> get folders => List.unmodifiable(_folders);
  List<VaultImageEntity> get images => List.unmodifiable(_images);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _folders = await _getFolders(_currentFolderId);
      _images = await _getImages(folderId: _currentFolderId);
      if (_currentFolderId != null) {
        final f = await _repository.getFolder(_currentFolderId!);
        _currentFolderName = f?.name;
      } else {
        _currentFolderName = null;
      }
    } catch (e, st) {
      _error = e.toString();
      assert(() {
        debugPrintStack(stackTrace: st);
        return true;
      }());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> enterFolder(String folderId) async {
    _currentFolderId = folderId;
    await refresh();
  }

  Future<void> goUp() async {
    if (_currentFolderId == null) {
      return;
    }
    final f = await _repository.getFolder(_currentFolderId!);
    _currentFolderId = f?.parentId;
    await refresh();
  }

  Future<void> createFolder(String name) async {
    await _createFolder(name, _currentFolderId);
    await refresh();
  }

  Future<void> deleteFolder(String folderId) async {
    await _deleteFolder(folderId);
    if (_currentFolderId != null) {
      final still = await _repository.getFolder(_currentFolderId!);
      if (still == null) {
        _currentFolderId = null;
      }
    }
    await refresh();
  }

  Future<Uint8List> loadDecryptedBytes(String storageKey) {
    return _repository.getDecryptedImageBytes(storageKey);
  }

  Future<void> deleteImage(String storageKey) async {
    await _deleteImage(storageKey);
    await refresh();
  }
}
