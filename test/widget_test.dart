import 'package:flutter_test/flutter_test.dart';
import 'package:limage/core/constants/app_constants.dart';
import 'package:limage/core/services/auth_storage_service.dart';
import 'package:limage/core/utils/encryption_service.dart';
import 'package:limage/core/utils/password_hasher.dart';
import 'package:limage/features/vault/data/datasources/vault_local_datasource.dart';
import 'package:limage/features/vault/data/repositories/vault_repository_impl.dart';
import 'package:limage/features/vault/domain/repositories/vault_repository.dart';
import 'package:limage/features/vault/domain/usecases/create_folder_usecase.dart';
import 'package:limage/features/vault/domain/usecases/delete_folder_usecase.dart';
import 'package:limage/features/vault/domain/usecases/delete_image_usecase.dart';
import 'package:limage/features/vault/domain/usecases/get_folders_usecase.dart';
import 'package:limage/features/vault/domain/usecases/get_images_usecase.dart';
import 'package:limage/features/vault/domain/usecases/import_images_usecase.dart';
import 'package:limage/features/vault/presentation/providers/vault_auth_provider.dart';
import 'package:limage/features/vault/presentation/providers/vault_gallery_provider.dart';
import 'package:limage/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App shows login when vault is locked', (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();
    final encryption = EncryptionService();
    final authStorage = AuthStorageService(prefs);
    if (!authStorage.hasPasswordConfigured) {
      await authStorage.setPasswordHash(
        PasswordHasher.hashPassword(AppConstants.defaultVaultPassword),
      );
    }
    final vaultDatasource = VaultLocalDatasource(prefs);
    final vaultRepository = VaultRepositoryImpl(vaultDatasource, encryption);
    final importImages = ImportImagesUseCase(vaultRepository);
    final getImages = GetImagesUseCase(vaultRepository);
    final getFolders = GetFoldersUseCase(vaultRepository);
    final deleteImage = DeleteImageUseCase(vaultRepository);
    final createFolder = CreateFolderUseCase(vaultRepository);
    final deleteFolder = DeleteFolderUseCase(vaultRepository);

    await tester.pumpWidget(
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

    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Limage Vault'), findsOneWidget);
    expect(find.text('Unlock'), findsOneWidget);
  });
}
