# Menjalankan ReFood di Windows dan Android

ReFood menghubungkan pembeli dengan penjual makanan surplus. Pembeli mencari produk dan membuat pesanan untuk diambil di toko. Penjual mengelola produk, foto, stok, dan status pesanan. Pembayaran dilakukan saat pengambilan.

Laravel 12 dan Sanctum menangani API. SQLite menyimpan akun, kategori, produk, stok, token, dan pesanan di `backend/database/database.sqlite`. Aplikasi Windows, web, dan emulator memakai API dan database yang sama. Setup lokal memakai SQLite yang sudah tersedia melalui PHP, jadi tidak perlu akun Supabase atau service database tambahan.

## 1. Siapkan backend

Gunakan PHP 8.2 atau lebih baru dengan `pdo_sqlite` dan `fileinfo`, Composer 2, dan Flutter stable. Konfigurasi Windows dan Android menggunakan template Flutter 3.47.2. Composer dapat memakai ekstensi PHP `zip` atau program 7-Zip untuk membongkar paket. Di XAMPP, `php --ini` menunjukkan lokasi `php.ini` yang dipakai PowerShell.

Dari folder utama proyek, jalankan perintah ini. Opsi `-ExecutionPolicy Bypass` berlaku hanya pada proses PowerShell untuk setup tersebut.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -Demo
```

Script memasang dependensi, membuat `.env` dan kunci aplikasi bila diperlukan, menerapkan migrasi, lalu mengisi kategori dan data demo. Menjalankan ulang setup mempertahankan data yang sudah ada, termasuk stok dan kata sandi akun. Hilangkan `-Demo` jika hanya ingin kategori dasar.

Jika Composer tersedia sebagai file `composer.phar`, tambahkan `-ComposerPhar C:\lokasi\composer.phar` di akhir perintah. Di workspace ini, perintahnya `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -Demo -ComposerPhar .\.local\composer.phar`.

Pada terminal yang sama, jalankan API dan biarkan terminal terbuka.

```powershell
cd backend
php artisan serve --host=127.0.0.1 --port=8000
```

Cek dari terminal lain dengan `(Invoke-WebRequest -UseBasicParsing http://127.0.0.1:8000/up).StatusCode`. Hasilnya `200`. Foto disimpan di `backend/storage/app/public/foods` dan dilayani Laravel melalui `/storage/foods/…`.

| Akun demo | Email | Password |
| --- | --- | --- |
| Pembeli | `customer@refood.com` | `12345678` |
| Penjual 1 | `seller@refood.com` | `12345678` |
| Penjual 2 | `seller2@refood.com` | `12345678` |

## 2. Jalankan aplikasi Windows dulu

Untuk build Windows native, periksa `flutter doctor -v`. Bagian Visual Studio membutuhkan workload **Desktop development with C++**. [Panduan Flutter untuk Windows](https://docs.flutter.dev/platform-integration/windows/setup).

Jalankan perintah ini dari folder utama di terminal kedua.

```powershell
cd refood
flutter pub get
flutter run -d windows
```

Login sebagai pembeli dan cek katalog. Windows dan mode web memakai `http://127.0.0.1:8000/api` secara bawaan. Untuk menjalankan di browser, gunakan `flutter run -d chrome`.

## 3. Jalankan di emulator Android

Buat atau nyalakan perangkat virtual di Android Studio Device Manager. Untuk perangkat virtual `Pixel_7`, jalankan perintah ini dari folder `refood`.

```powershell
$env:ANDROID_HOME = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
flutter emulators --launch Pixel_7
flutter devices
flutter run -d emulator-5554
```

Gunakan ID yang ditampilkan `flutter devices` jika berbeda. Sesuaikan `ANDROID_HOME` jika Android Studio menyimpan SDK di lokasi lain. Emulator memakai `http://10.0.2.2:8000/api` secara bawaan. [Panduan Android Flutter](https://docs.flutter.dev/platform-integration/android/setup) dan [alamat jaringan emulator Android](https://developer.android.com/studio/run/emulator-networking-address).

Jika `flutter devices` menampilkan emulator sebagai `offline` setelah Quick Boot, gunakan **Cold Boot** di Device Manager dan tunggu Android selesai menyala. [Pemecahan masalah emulator](https://developer.android.com/studio/run/emulator-troubleshooting).

Untuk port atau alamat khusus, tambahkan `--dart-define=API_BASE_URL=alamat-api` pada `flutter run`. Mode debug Android mendukung HTTP lokal. Build rilis Android memakai URL HTTPS.

## Pasang APK demo di HP Android

Untuk membuat ulang APK dari folder `refood/`, jalankan `flutter build apk --debug`. APK tersedia di `build/app/outputs/flutter-apk/app-debug.apk`.

1. Pasang APK demo di HP dan sambungkan HP serta laptop ke Wi-Fi yang sama.
2. Dari `backend/`, jalankan `php artisan serve --host=0.0.0.0 --port=8000`. Jika API sebelumnya masih berjalan dengan `--host=127.0.0.1`, hentikan proses tersebut lebih dulu dengan `Ctrl+C`.
3. Jalankan `ipconfig` pada laptop dan catat alamat IPv4 dari adaptor Wi-Fi.
4. Di layar masuk ReFood, ketuk **Alamat server**, masukkan `http://IP-LAPTOP:8000/api` dengan alamat IPv4 tadi, lalu ketuk **Simpan**. Coba dengan akun demo di atas.

Menu **Alamat server** tersedia dalam build debug Android. Alamat disimpan di perangkat. Pada emulator, alamat bawaan sudah mengarah ke `http://10.0.2.2:8000/api`.

## Database lama dan pengujian

- Untuk database MySQL ReFood yang sudah dipakai, isi `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, dan `DB_PASSWORD` di `backend/.env`. Aktifkan `pdo_mysql` dan jalankan `php artisan migrate` dari `backend`. Migrasi memperhitungkan tabel token yang mungkin sudah dibuat Sanctum dan menambahkan kolom profil yang mungkin belum ada. Lakukan migrasi pada salinan database lama terlebih dahulu. Setup proyek ini sudah diuji dengan SQLite.
- Jalankan `php vendor/bin/phpunit` dari `backend` untuk menguji autentikasi, profil, katalog, unggah foto, dan pesanan pada SQLite dalam memori.
- Jalankan `flutter analyze` dan `flutter test` dari `refood`. Untuk menguji alur pesanan antarakun pada aplikasi Windows, isi database uji terpisah dengan `DemoDataSeeder` dan jalankan `flutter test integration_test/order_flow_test.dart -d windows`. Untuk Android, gunakan `-d emulator-5554` atau ID dari `flutter devices`. Jika API uji memakai port khusus, sertakan `--dart-define=API_BASE_URL=alamat-api`. Tes mengubah nama pembeli demo, membuat satu pesanan, lalu membatalkannya.

## Struktur proyek

```text
backend/                  Laravel API, migrasi, seeder, dan tes API
  database/               SQLite lokal dan data awal
  storage/app/public/     Foto produk yang diunggah
refood/                   Flutter untuk Windows, Android, dan web
  lib/app/                Layanan API, model, layar, dan navigasi
  assets/                 Gambar yang dibundel dengan aplikasi
  test/                   Tes widget dan model
  integration_test/       Tes alur pembeli dan penjual
scripts/setup.ps1         Setup backend dari PowerShell
```

API publik mencakup registrasi dan login (`POST /api/register`, `POST /api/login`), kategori (`GET /api/categories`), dan katalog (`GET /api/foods`, filter `q` dan `category`). Token Bearer Sanctum digunakan untuk profil (`GET` dan `PUT /api/user`), logout (`POST /api/logout`), perubahan produk, serta pesanan (`GET` dan `POST /api/orders`, `PATCH /api/orders/{id}/status`). Foto produk baru dikirim melalui multipart. Untuk mengganti foto, kirim multipart dengan `POST /api/foods/{id}` dan field `_method=PUT`.
