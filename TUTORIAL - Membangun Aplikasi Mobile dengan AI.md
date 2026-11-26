# Tutorial: Membangun Aplikasi Mobile dengan Bantuan AI

Studi kasus: **Orenji**, aplikasi e-commerce mobile berbasis **Flutter + GetX** dengan backend **Laravel**.
Dokumen ini merangkum alur dari folder kosong + PRD, sampai AI membangun kode dan APK, lalu aplikasi dijalankan di Chrome.

> **Cara pakai screenshot:** simpan screenshot Anda di folder `screenshots/` di sebelah file ini dengan nama sesuai caption, lalu isi/ganti placeholder `![...](...)`. Jika nama file berbeda, ubah saja path-nya.

---

## 1. Kapan AI Mulai Bekerja?

Jawaban singkat: **AI mulai bekerja saat Anda memberi perintah untuk membaca PRD**, bukan saat folder dibuat.

Alur kasus Anda:

```text
1. Buat folder kosong: flutter_app/ dan laravel_app/        <- belum ada AI
2. Masukkan file PRD ke folder kerja                        <- belum ada AI
3. Prompt: "Baca PRD ini, lalu bangun BE dan FE"            <- AI MULAI bekerja
4. AI membaca PRD -> merancang struktur -> menulis kode
5. Prompt: "Cek error, perbaiki, jalankan analyze"
6. Prompt: "Build APK" -> flutter build apk --release
7. Aplikasi dijalankan (Chrome untuk web / APK untuk Android)
```

Artinya:

| Momen | Siapa yang bekerja |
|---|---|
| Membuat folder kosong | Anda (manual) |
| Menaruh file PRD | Anda (manual) |
| Memerintahkan AI "baca PRD" | **AI mulai membaca & memahami spesifikasi** |
| Generate backend + frontend | **AI menulis kode** |
| Verifikasi & perbaikan error | **AI + Anda** |
| Build APK | AI menjalankan perintah build; Android SDK yang memproses |

![Prompt AI membaca PRD saat folder masih kosong](screenshots/10-alur-ai-prd.png)
*Gambar 1. Folder masih kosong, PRD dimasukkan, lalu AI diperintahkan membacanya.*

---

## 2. Prompt Awal yang Dipakai

Gunakan prompt yang meminta AI **membaca dulu**, baru menulis kode:

```text
Baca file "PRD - Orenji Aplikasi E-Commerce Mobile (Flutter + GetX).md"
di folder ini. Jangan langsung menulis kode.

Ringkas dulu:
- daftar fitur yang harus dibuat,
- daftar endpoint backend,
- daftar model/entitas,
- alur navigasi aplikasi.

Jika ada yang ambigu, tanyakan. Setelah ringkasan disetujui,
generate backend Laravel di folder laravel_app/ dan frontend Flutter + GetX
di folder flutter_app/ (keduanya masih kosong).
```

Prompt lanjutan setelah kode dibuat:

```text
Implementasikan semua fitur di PRD. Jalankan `flutter analyze` dan `flutter test`,
perbaiki semua error, lalu build APK release.
```

![Ringkasan PRD yang dibaca AI](screenshots/03-prd-prompt.png)
*Gambar 2. Hasil ringkasan PRD sebelum AI generate kode.*

---

## 3. Prasyarat

```powershell
flutter --version
flutter doctor
php -v
composer -V
```

Untuk build APK, pastikan Android SDK terdeteksi (`ANDROID_HOME` / `ANDROID_SDK_ROOT`) dan JDK terpasang. Di mesin ini: `ANDROID_HOME=C:\Users\ADMIN\AppData\Local\Android\Sdk`.

Untuk menjalankan di Chrome, `flutter devices` harus menampilkan `Chrome (web)`:

```powershell
cd flutter_app
flutter devices
```

![Hasil flutter doctor dan flutter devices](screenshots/02-flutter-doctor-devices.png)
*Gambar 3. Flutter, Chrome, PHP, Composer, dan Android SDK terdeteksi.*

---

## 4. Apa yang Dihasilkan AI dari PRD

| Komponen | Teknologi | Hasil |
|---|---|---|
| Backend | Laravel 11 + PHP 8.3 | API JSON di `routes/api.php` (data mock, tanpa database) |
| Frontend | Flutter 3.x + GetX | Module view/controller/binding, model, provider, routing |
| Web | Chrome | Build untuk development & demo |
| APK | Android | `app-release.apk` dari `flutter build apk` |

Struktur akhir:

```text
les-vibecode/
├── PRD - Orenji ... .md
├── laravel_app/
├── flutter_app/
└── TUTORIAL - Membangun Aplikasi Mobile dengan AI.md
```

Endpoint yang dibuat AI dari PRD:

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/home` | Banner, kategori, flash sale, rekomendasi |
| GET | `/api/categories` | Daftar kategori |
| GET | `/api/products?q=&category_id=` | Daftar produk + filter |
| GET | `/api/products/{id}` | Detail produk |
| POST | `/api/auth/login` | Login (mock token) |
| POST | `/api/auth/register` | Registrasi |
| GET | `/api/auth/profile` | Profil user |
| GET | `/api/shipping/options` | Opsi pengiriman |
| POST | `/api/coupons/validate` | Validasi kupon |

![Kode endpoint Laravel hasil generate](screenshots/04-laravel-api.png)
*Gambar 4. Endpoint API Laravel yang dibuat AI dari PRD.*

![Struktur module Flutter hasil generate](screenshots/05-flutter-struktur.png)
*Gambar 5. Struktur module Flutter hasil generate AI.*

---

## 5. Jalankan Backend

```powershell
cd C:\Users\ADMIN\les-vibecode\laravel_app
composer install
php artisan key:generate
php artisan serve
```

Uji cepat:

```powershell
Invoke-WebRequest http://127.0.0.1:8000/api/home
```

![Respons API /api/home](screenshots/06-api-home.png)
*Gambar 6. Backend aktif dan mengembalikan JSON.*

---

## 6. Jalankan Flutter di Chrome

```powershell
cd C:\Users\ADMIN\les-vibecode\flutter_app
flutter pub get
flutter run -d chrome
```

![Aplikasi berjalan di Chrome](screenshots/07-flutter-chrome.png)
*Gambar 7. Aplikasi Flutter tampil di Chrome.*

> Jika layar putih: tunggu compile selesai, baca log terminal `flutter run`, lalu refresh Chrome.

---

## 7. Build APK

Ini bagian yang sering tertukar dengan `flutter run -d chrome`. Chrome memakai build **web**, sedangkan APK memakai build **Android**:

```powershell
cd C:\Users\ADMIN\les-vibecode\flutter_app
flutter build apk --release
```

Hasil:

```text
flutter_app\build\app\outputs\flutter-apk\app-release.apk
```

Variasi lain:

```powershell
flutter build apk --debug              # untuk testing
flutter build apk --split-per-abi      # APK terpisah per arsitektur
flutter build appbundle                 # untuk upload ke Play Store
```

![Hasil build APK](screenshots/11-build-apk.png)
*Gambar 8. Perintah `flutter build apk --release` berhasil dan path APK di-terminal.*

---

## 8. Hubungkan Frontend ke Backend

Empat titik yang diubah AI:

**1. Alamat API** — `lib/app/core/constants/api_constants.dart`

```dart
static String get baseUrl {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000/api';
  }
  return 'http://localhost:8000/api';
}
```

- Chrome/desktop → `localhost:8000`
- Emulator Android → `10.0.2.2:8000`
- HP fisik → ganti dengan IP LAN komputer, atau `--dart-define=API_BASE_URL=...`

**2. Service API** — `lib/app/core/network/api_service.dart`

Membungkus `ApiClient` (Dio) menjadi method typed: `getBanners()`, `getCategories()`, `getProducts()`, `getProductById()`, `getShippingOptions()`, `validateCoupon()`, `login()`, `register()`.

**3. Registrasi DI** — `lib/app/bindings/initial_binding.dart`

```dart
Get.put<ApiClient>(ApiClient(storageService: storage), permanent: true);
Get.put<ApiService>(ApiService(client: Get.find<ApiClient>()), permanent: true);
```

**4. Lapisan data** — `lib/app/data/providers/mock_data_provider.dart`

Method yang punya endpoint memanggil API lebih dulu; jika gagal, fallback ke data mock lokal. Cart, wishlist, order, dan alamat tetap lokal karena belum ada endpoint-nya.

![Kode ApiService dan integrasi](screenshots/08-api-service.png)
*Gambar 9. Lapisan ApiService yang menghubungkan Flutter dan Laravel.*

---

## 9. Verifikasi

```powershell
cd flutter_app
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```

Status endpoint yang diuji:

| Endpoint | Status |
|---|---|
| `/api/home` | 200 |
| `/api/categories` | 200 |
| `/api/products?q=sony` | 200 |
| `/api/products/p_01` | 200 |
| `/api/auth/login` | 200 |
| `/api/auth/register` | 201 |
| `/api/coupons/validate` | 200 |
| `/api/shipping/options` | 200 |

![Hasil verifikasi build](screenshots/09-verifikasi.png)
*Gambar 10. `flutter analyze` tanpa error, build web dan APK berhasil.*

---

## 10. Tips Prompt & Troubleshooting

1. **Satu prompt, satu tujuan.** Misalnya “tambahkan filter harga”, bukan “perbaiki semuanya”.
2. **Sertakan path file** agar AI mengubah file yang tepat.
3. **Minta AI membaca dulu**, lalu minta ringkasan, baru generate kode.
4. **Minta verifikasi otomatis**: `flutter analyze`, `flutter test`, lalu uji endpoint.
5. **Review manual**: cek CORS, token, dan fallback data.

| Gejala | Penyebab | Solusi |
|---|---|---|
| AI tidak membaca PRD | Prompt tidak menyebut path file | Sertakan nama/lokasi file PRD di prompt |
| Layar putih di Chrome | Compile belum selesai / error | Tunggu, baca terminal, refresh |
| Data tidak berubah | Backend belum aktif | `php artisan serve`, refresh aplikasi |
| CORS error | Origin tidak diizinkan | Cek header `Access-Control-Allow-Origin` |
| Emulator gagal akses API | `localhost` bukan host | Pakai `10.0.2.2:8000` |
| Build APK gagal | Android SDK/JDK belum ada | Cek `flutter doctor --android-licenses` |

---

## 11. Checklist Screenshot

| No | File | Isi |
|---|---|---|
| 1 | `10-alur-ai-prd.png` | Folder kosong + PRD + prompt AI membaca |
| 2 | `03-prd-prompt.png` | Ringkasan PRD hasil bacaan AI |
| 3 | `02-flutter-doctor-devices.png` | `flutter doctor` / `flutter devices` |
| 4 | `04-laravel-api.png` | Endpoint Laravel |
| 5 | `05-flutter-struktur.png` | Struktur module Flutter |
| 6 | `06-api-home.png` | Respons `/api/home` |
| 7 | `07-flutter-chrome.png` | Aplikasi di Chrome |
| 8 | `11-build-apk.png` | Proses build APK |
| 9 | `08-api-service.png` | Kode integrasi API |
| 10 | `09-verifikasi.png` | Hasil analyze/build |

---

## 12. Ringkasan Perintah

```powershell
# Backend
cd laravel_app
composer install
php artisan key:generate
php artisan serve

# Frontend - Chrome
cd flutter_app
flutter pub get
flutter run -d chrome

# Frontend - APK
flutter build apk --release

# Verifikasi
flutter analyze
flutter test
flutter build web --release
```

Kesimpulannya: folder kosong bukanlah pekerjaan AI. AI mulai bekerja tepat saat Anda memerintahkan untuk **membaca PRD**; dari situ AI merancang, menulis backend/frontend, memperbaiki error, dan menjalankan build APK setelah kode siap.
