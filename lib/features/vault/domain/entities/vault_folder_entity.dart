/// A folder in the vault tree (display name + stable id used on disk).
class VaultFolderEntity {
  const VaultFolderEntity({
    required this.id,
    required this.name,
    required this.parentId,
  });

  final String id;
  final String name;

  /// Parent folder id, or null when this folder is directly under vault root.
  final String? parentId;
}
