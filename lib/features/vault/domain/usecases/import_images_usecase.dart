import 'dart:typed_data';

import '../repositories/vault_repository.dart';

class ImportImagesUseCase {
  ImportImagesUseCase(this._repository);

  final VaultRepository _repository;

  Future<void> call(Iterable<Uint8List> images, {String? folderId}) async {
    for (final bytes in images) {
      await _repository.importImageBytes(bytes, folderId);
    }
  }
}
