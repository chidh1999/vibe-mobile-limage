import '../../domain/entities/vault_folder_entity.dart';

class VaultFolderModel {
  const VaultFolderModel({
    required this.id,
    required this.name,
    required this.parentId,
  });

  final String id;
  final String name;
  final String? parentId;

  VaultFolderEntity toEntity() => VaultFolderEntity(
        id: id,
        name: name,
        parentId: parentId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'parentId': parentId,
      };

  factory VaultFolderModel.fromJson(Map<String, dynamic> json) {
    return VaultFolderModel(
      id: json['id'] as String,
      name: json['name'] as String,
      parentId: json['parentId'] as String?,
    );
  }
}
