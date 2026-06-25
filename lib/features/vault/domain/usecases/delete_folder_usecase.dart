import '../repositories/vault_repository.dart';

class DeleteFolderUseCase {
  DeleteFolderUseCase(this._repository);

  final VaultRepository _repository;

  Future<void> call(String folderId) => _repository.deleteFolder(folderId);
}
