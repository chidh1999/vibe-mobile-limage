import '../entities/vault_folder_entity.dart';
import '../repositories/vault_repository.dart';

class GetFoldersUseCase {
  GetFoldersUseCase(this._repository);

  final VaultRepository _repository;

  Future<List<VaultFolderEntity>> call(String? parentId) =>
      _repository.getFolders(parentId);
}
