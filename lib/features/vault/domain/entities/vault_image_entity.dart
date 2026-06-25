/// Domain entity for a stored vault image.
class VaultImageEntity {
  const VaultImageEntity({required this.id});

  /// Relative path under the vault root (e.g. `171234123.dat` or `f1/f2/x.dat`).
  final String id;
}
