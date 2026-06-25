import '../repositories/vault_repository.dart';

class DeleteImageUseCase {
  DeleteImageUseCase(this._repository);

  final VaultRepository _repository;

  Future<void> call(String id) => _repository.deleteImage(id);
}
