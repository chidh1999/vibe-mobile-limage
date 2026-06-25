import '../entities/vault_image_entity.dart';
import '../repositories/vault_repository.dart';

class GetImagesUseCase {
  GetImagesUseCase(this._repository);

  final VaultRepository _repository;

  Future<List<VaultImageEntity>> call({String? folderId}) =>
      _repository.getImages(folderId);
}
