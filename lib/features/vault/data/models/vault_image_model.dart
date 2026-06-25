import '../../domain/entities/vault_image_entity.dart';

class VaultImageModel {
  const VaultImageModel({required this.id});

  final String id;

  VaultImageEntity toEntity() => VaultImageEntity(id: id);

  factory VaultImageModel.fromEntity(VaultImageEntity e) =>
      VaultImageModel(id: e.id);
}
