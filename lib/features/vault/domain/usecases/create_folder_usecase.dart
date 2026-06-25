import '../repositories/vault_repository.dart';

class CreateFolderUseCase {
  CreateFolderUseCase(this._repository);

  final VaultRepository _repository;

  Future<String> call(String name, String? parentId) =>
      _repository.createFolder(name, parentId);
}
