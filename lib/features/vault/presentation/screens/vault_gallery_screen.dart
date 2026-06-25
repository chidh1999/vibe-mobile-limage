import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/vault_auth_provider.dart';
import '../providers/vault_gallery_provider.dart';
import '../widgets/vault_folder_tile.dart';
import '../widgets/vault_image_tile.dart';
import 'import_screen.dart';
import 'vault_image_viewer_screen.dart';

class VaultGalleryScreen extends StatefulWidget {
  const VaultGalleryScreen({super.key});

  @override
  State<VaultGalleryScreen> createState() => _VaultGalleryScreenState();
}

class _VaultGalleryScreenState extends State<VaultGalleryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VaultGalleryProvider>().refresh();
    });
  }

  Future<void> _confirmDeleteImage(String storageKey) async {
    final scheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error, size: 28),
        title: const Text('Delete image'),
        content: const Text('Remove this image from the vault?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<VaultGalleryProvider>().deleteImage(storageKey);
    }
  }

  Future<void> _confirmDeleteFolder(String folderId, String folderName) async {
    final scheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.folder_delete_rounded, color: scheme.error, size: 28),
        title: const Text('Delete folder'),
        content: Text(
          'Delete "$folderName" and everything inside it? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<VaultGalleryProvider>().deleteFolder(folderId);
    }
  }

  Future<void> _showNewFolderDialog() async {
    final scheme = Theme.of(context).colorScheme;
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.create_new_folder_rounded, color: scheme.primary, size: 28),
        title: const Text('New folder'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Folder name',
            hintText: 'e.g. Travel, Family',
          ),
          autofocus: true,
          onSubmitted: (_) => Navigator.pop(ctx, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    final name = controller.text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
    if (ok == true && mounted) {
      if (name.isEmpty) {
        return;
      }
      try {
        await context.read<VaultGalleryProvider>().createFolder(name);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }
    }
  }

  void _lock() {
    context.read<VaultAuthProvider>().lock();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gallery = context.watch<VaultGalleryProvider>();
    final total = gallery.folders.length + gallery.images.length;

    return Container(
      decoration: AppTheme.screenBackgroundGradient(scheme),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: gallery.isAtRoot
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => gallery.goUp(),
                ),
          title: Text(gallery.appBarTitle),
          flexibleSpace: Container(
            decoration: AppTheme.appBarGradient(scheme),
          ),
          actions: [
            IconButton(
              tooltip: 'New folder',
              icon: const Icon(Icons.create_new_folder_outlined),
              onPressed: gallery.loading ? null : _showNewFolderDialog,
            ),
            IconButton(
              tooltip: 'Import photos',
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: gallery.loading
                  ? null
                  : () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => ImportScreen(
                            folderId: gallery.currentFolderId,
                          ),
                        ),
                      );
                      if (mounted) {
                        await gallery.refresh();
                      }
                    },
            ),
            IconButton(
              tooltip: 'Lock',
              icon: const Icon(Icons.lock_outline_rounded),
              onPressed: _lock,
            ),
          ],
        ),
        body: gallery.loading
            ? Center(
                child: CircularProgressIndicator(
                  color: scheme.primary,
                  strokeWidth: 2.5,
                ),
              )
            : gallery.error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        gallery.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  )
                : total == 0
                    ? _EmptyVaultState(onImport: () async {
                        await Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => ImportScreen(
                              folderId: gallery.currentFolderId,
                            ),
                          ),
                        );
                        if (mounted) {
                          await gallery.refresh();
                        }
                      })
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: total,
                        itemBuilder: (context, index) {
                          if (index < gallery.folders.length) {
                            final folder = gallery.folders[index];
                            return VaultFolderTile(
                              folder: folder,
                              onOpen: () => gallery.enterFolder(folder.id),
                              onDelete: () => _confirmDeleteFolder(
                                folder.id,
                                folder.name,
                              ),
                            );
                          }
                          final imageIndex = index - gallery.folders.length;
                          final key = gallery.images[imageIndex].id;
                          return VaultImageTile(
                            imageId: key,
                            loadBytes: () => gallery.loadDecryptedBytes(key),
                            onView: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => VaultImageViewerScreen(
                                    loadBytes: () =>
                                        gallery.loadDecryptedBytes(key),
                                  ),
                                ),
                              );
                            },
                            onDelete: () => _confirmDeleteImage(key),
                          );
                        },
                      ),
      ),
    );
  }
}

class _EmptyVaultState extends StatelessWidget {
  const _EmptyVaultState({required this.onImport});

  final Future<void> Function() onImport;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.surfaceContainerHigh.withValues(alpha: 0.75),
                border: Border.all(
                  color: scheme.outline.withValues(alpha: 0.1),
                ),
              ),
              child: Icon(
                Icons.photo_library_outlined,
                size: 52,
                color: scheme.primary.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Nothing here yet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Create a folder or import photos. Everything stays encrypted on this device.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.6),
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Import photos'),
            ),
          ],
        ),
      ),
    );
  }
}
