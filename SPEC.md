# Limage Vault — Đặc tả dự án (Project Spec)

## 1. Tổng quan

**Limage** (package: `limage`) là ứng dụng mobile **két ảnh riêng tư** (private photo vault), ưu tiên **Android**. Người dùng mở khóa bằng mật khẩu, import ảnh từ gallery, lưu **đã mã hóa** trong bộ nhớ nội bộ app, xem theo thư mục và xóa khi cần.

| Hạng mục | Giá trị |
|----------|---------|
| Tên app | Limage Vault |
| Phiên bản | 1.0.0+1 |
| SDK Dart | ^3.11.4 |
| Flutter | stable (3.41.x) |
| Nền tảng chính | Android |
| Web | Không hỗ trợ (chặn có chủ đích) |

---

## 2. Mục tiêu & phạm vi

### Mục tiêu

- Bảo vệ ảnh: file trên đĩa **không đọc được** như JPG/PNG thông thường.
- Chỉ app (với đúng mật khẩu phiên) mới giải mã và hiển thị.
- Tổ chức ảnh theo **cây thư mục** (folder lồng folder).
- Kiến trúc rõ ràng, dễ mở rộng (repository + use case).

### Ngoài phạm vi (hiện tại)

- Đồng bộ cloud, chia sẻ ảnh, export ra gallery hệ thống.
- Sinh trắc học / PIN riêng.
- Đổi mật khẩu trong UI (hash cố định sau lần cài đầu).
- Chạy trên Flutter Web.

---

## 3. Công nghệ (Tech stack)

| Thành phần | Công nghệ / package |
|------------|---------------------|
| Framework | **Flutter** (Material 3) |
| Ngôn ngữ | **Dart** |
| State management | **provider** (`ChangeNotifier`) |
| Mã hóa | **encrypt** (AES-CBC), **crypto** (SHA-256) |
| Lưu metadata | **shared_preferences** (JSON) |
| Đường dẫn file | **path_provider** → `getApplicationDocumentsDirectory()` |
| Chọn ảnh | **image_picker** (`pickMultiImage`) |
| Build Android | Gradle (Kotlin), `minSdk` theo Flutter mặc định |

---

## 4. Kiến trúc phần mềm

Feature-based + Clean Architecture (rút gọn):

```
lib/
├── main.dart
├── core/
│   ├── constants/      # Hằng số vault, prefs keys
│   ├── theme/          # AppTheme (dark, blue-gray)
│   ├── services/       # AuthStorageService
│   └── utils/          # PasswordHasher, EncryptionService
├── features/vault/
│   ├── domain/         # Entities, Repository interface, Use cases
│   ├── data/           # Datasource, Repository impl, Models
│   └── presentation/   # Screens, Widgets, Providers
└── shared/widgets/     # AppShell, WebUnsupportedApp
```

### Luồng phụ thuộc

```
UI (Screens) → Providers → Use cases → VaultRepository → VaultLocalDatasource
                                                      ↘ EncryptionService (session key)
AuthStorageService (password hash only)
```

### Use cases chính

| Use case | Mô tả |
|----------|--------|
| `ImportImagesUseCase` | Mã hóa và lưu nhiều ảnh vào folder hiện tại |
| `GetImagesUseCase` | Liệt kê ảnh trong folder |
| `GetFoldersUseCase` | Liệt kê subfolder |
| `CreateFolderUseCase` | Tạo thư mục con |
| `DeleteImageUseCase` | Xóa một file `.dat` |
| `DeleteFolderUseCase` | Xóa cả cây thư mục (kèm ảnh bên trong) |

---

## 5. Luồng hoạt động

### 5.1 Khởi động & xác thực

```mermaid
flowchart TD
  A[Mở app] --> B{Web?}
  B -->|Có| C[WebUnsupportedApp]
  B -->|Không| D{Đã có password hash?}
  D -->|Chưa| E[Lưu SHA-256 mật khẩu mặc định lần đầu]
  D -->|Rồi| F[LoginScreen]
  E --> F
  F --> G[Nhập mật khẩu]
  G --> H{Hash khớp?}
  H -->|Không| F
  H -->|Có| I[Sinh session key AES từ password]
  I --> J[VaultGalleryScreen]
```

- **Không** tự mở khóa khi mở app — phải bấm **Unlock**.
- Chỉ lưu **hash SHA-256** của mật khẩu; không lưu plaintext trong prefs.
- Khóa AES chỉ tồn tại **trong RAM** (`EncryptionService._sessionKey`) khi đã unlock.
- **Lock** (nút khóa): xóa session key → quay lại Login.

### 5.2 Import ảnh

1. User chọn ảnh từ gallery (`image_picker`).
2. Đọc bytes vào RAM (`Uint8List`).
3. `EncryptionService.encryptBytes`: AES-256-CBC, IV ngẫu nhiên 16 byte **đặt trước** ciphertext.
4. Ghi file `.dat` vào thư mục vault (root hoặc folder đang mở).
5. **Không** ghi file ảnh gốc (.jpg) ra đĩa.

### 5.3 Xem ảnh

1. Grid: mỗi ô gọi `getDecryptedImageBytes` → giải mã trong RAM → `Image.memory`.
2. Chạm ô ảnh → `VaultImageViewerScreen` + `InteractiveViewer` (pinch zoom).
3. Mỗi lần xem có thể giải mã lại từ file `.dat` (không cache file plaintext).

### 5.4 Thư mục

- **Metadata** (tên hiển thị, `parentId`): JSON trong SharedPreferences (`vault_folders_json`).
- **Trên đĩa**: thư mục thật dưới `.../vault/<id>/<id>/.../`.
- Ảnh trong folder: `.../vault/<chuỗi_id>/.../<timestamp>.dat`.
- **Xóa folder**: `delete(recursive: true)` — xóa toàn bộ ảnh và subfolder trên đĩa + metadata.

---

## 6. Bảo mật & lưu trữ

### 6.1 Vị trí lưu file

| Loại | Vị trí |
|------|--------|
| File ảnh mã hóa | `{ApplicationDocumentsDirectory}/vault/` |
| Extension | `.dat` (không phải `.jpg`) |
| Metadata folder | SharedPreferences |
| Password hash | SharedPreferences (`vault_password_hash_sha256`) |

**Không** dùng external/public storage.

### 6.2 Định dạng file mã hóa

```
[ 16 byte IV ][ ciphertext AES-CBC PKCS7 ]
```

- **Khóa**: `SHA-256(password)` → 32 byte (AES-256).
- **IV**: random mỗi file (`Random.secure()`).

### 6.3 Điều gì xảy ra nếu lấy được file `.dat`?

- Biết đường dẫn **chưa đủ** để xem ảnh — cần đúng mật khẩu (khóa giải mã).
- File là dữ liệu nhị phân, không mở bằng app ảnh thường.

### 6.4 Hạn chế bảo mật (cần biết)

- Hash và key material đều từ cùng `SHA-256(password)` — ai có hash từ prefs có thể suy ra key (mô hình đơn giản).
- Mật khẩu mặc định lần đầu cài có trong source (`AppConstants`) — **không** nên public repo nếu dùng mặc định đó.
- Root / malware / dump RAM khi đã unlock vẫn là mối đe dọa ngoài phạm vi “mã hóa file tĩnh”.

---

## 7. Giao diện (màn hình)

| Màn hình | Chức năng |
|----------|-----------|
| `LoginScreen` | Nhập mật khẩu, Unlock |
| `VaultGalleryScreen` | Lưới folder + ảnh, tạo folder, import, lock |
| `ImportScreen` | Chọn nhiều ảnh từ gallery |
| `VaultImageViewerScreen` | Xem full screen, zoom |
| `WebUnsupportedApp` | Thông báo không hỗ trợ trình duyệt |
| `AppShell` | Điều hướng Login ↔ Gallery theo `isUnlocked` |

Theme: dark, accent xanh-xám (`lib/core/theme/app_theme.dart`).

---

## 8. Build & triển khai

```bash
# Chạy debug (Android)
flutter run -d <device_id>

# APK release
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# App Bundle (Play Store)
flutter build appbundle
```

Yêu cầu: Android SDK, license đã chấp nhận (`flutter doctor`).

---

## 9. Cấu hình & hằng số quan trọng

File: `lib/core/constants/app_constants.dart`

| Hằng số | Ý nghĩa |
|---------|---------|
| `vaultSubdirectoryName` | `vault` |
| `encryptedFileExtension` | `.dat` |
| `prefKeyPasswordHash` | Key lưu hash mật khẩu |
| `prefKeyFoldersJson` | Key lưu cây folder |
| `defaultVaultPassword` | Mật khẩu gán hash **chỉ lần cài đầu** (nếu chưa có hash) |

---

## 10. Kiểm thử

- `test/widget_test.dart`: smoke test Login khi vault bị khóa.
- Chạy: `flutter test`, `flutter analyze`.

---

## 11. Roadmap gợi ý (chưa làm)

- Đổi mật khẩu / reset vault có xác nhận.
- KDF mạnh hơn (PBKDF2 / Argon2) tách hash và encryption key.
- `flutter_secure_storage` cho hash hoặc salt.
- Export ảnh đã giải mã (có cảnh báo).
- Tìm kiếm / đổi tên folder.

---

*Tài liệu này mô tả trạng thái codebase tại thời điểm spec được viết. Cập nhật file khi thay đổi kiến trúc hoặc bảo mật.*
