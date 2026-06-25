import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/services/auth_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/encryption_service.dart';
import 'core/utils/password_hasher.dart';
import 'features/vault/data/datasources/vault_local_datasource.dart';
import 'features/vault/data/repositories/vault_repository_impl.dart';
import 'features/vault/domain/repositories/vault_repository.dart';
import 'features/vault/domain/usecases/create_folder_usecase.dart';
import 'features/vault/domain/usecases/delete_folder_usecase.dart';
import 'features/vault/domain/usecases/delete_image_usecase.dart';
import 'features/vault/domain/usecases/get_folders_usecase.dart';
import 'features/vault/domain/usecases/get_images_usecase.dart';
import 'features/vault/domain/usecases/import_images_usecase.dart';
import 'features/vault/presentation/providers/vault_auth_provider.dart';
import 'features/vault/presentation/providers/vault_gallery_provider.dart';
import 'shared/widgets/app_shell.dart';
import 'shared/widgets/web_unsupported_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    runApp(const WebUnsupportedApp());
    return;
  }
  final prefs = await SharedPreferences.getInstance();

  final encryption = EncryptionService();
  final authStorage = AuthStorageService(prefs);

  final defaultPass = AppConstants.defaultVaultPassword;
  if (!authStorage.hasPasswordConfigured) {
    await authStorage.setPasswordHash(PasswordHasher.hashPassword(defaultPass));
  }
  // Do not unlock session here — user must tap Unlock on LoginScreen each launch.

  final vaultDatasource = VaultLocalDatasource(prefs);
  final vaultRepository = VaultRepositoryImpl(vaultDatasource, encryption);

  final importImages = ImportImagesUseCase(vaultRepository);
  final getImages = GetImagesUseCase(vaultRepository);
  final getFolders = GetFoldersUseCase(vaultRepository);
  final deleteImage = DeleteImageUseCase(vaultRepository);
  final createFolder = CreateFolderUseCase(vaultRepository);
  final deleteFolder = DeleteFolderUseCase(vaultRepository);

  runApp(
    MultiProvider(
      providers: [
        Provider<VaultRepository>.value(value: vaultRepository),
        Provider<ImportImagesUseCase>.value(value: importImages),
        ChangeNotifierProvider<VaultAuthProvider>(
          create: (_) => VaultAuthProvider(
            authStorage: authStorage,
            encryption: encryption,
          ),
        ),
        ChangeNotifierProvider<VaultGalleryProvider>(
          create: (_) => VaultGalleryProvider(
            getFolders: getFolders,
            getImages: getImages,
            deleteImage: deleteImage,
            createFolder: createFolder,
            deleteFolder: deleteFolder,
            repository: vaultRepository,
          ),
        ),
      ],
      child: const LimageApp(),
    ),
  );
}

class LimageApp extends StatelessWidget {
  const LimageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Limage Vault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.vaultDark(),
      home: const AppShell(),
    );
  }
}
