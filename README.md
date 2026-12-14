# UAS-Mobile-Praktikum-Refood

<img src="refood/assets/images/refood-logo.png" alt="Logo ReFood" width="96">

ReFood adalah aplikasi pemesanan makanan surplus untuk UAS Praktikum Mobile. Pembeli memesan lewat aplikasi, lalu mengambil makanan dan membayar langsung di toko.

## Fitur

| Pengguna | Yang bisa dilakukan |
| --- | --- |
| Pembeli | Cari makanan atau pilih kategori, lihat harga diskon, stok, dan jadwal pengambilan, lalu buat dan pantau pesanan. |
| Penjual | Tambah atau edit produk dan foto, atur stok, konfirmasi atau batalkan pesanan, dan tandai pesanan yang sudah diambil. |

Kedua peran dapat mendaftar, masuk, dan mengubah profil. Stok berkurang saat pembeli membuat pesanan dan kembali saat penjual membatalkannya.

## Jalankan di Windows

Siapkan **Git**, **Flutter stable**, **PHP 8.2+** dengan ekstensi `pdo_sqlite` dan `fileinfo`, serta **Composer 2**. Untuk menjalankan aplikasi Windows native, instal Visual Studio dengan workload **Desktop development with C++**. Cek instalasi Flutter dengan `flutter doctor -v`.

### 1. Nyalakan API dan siapkan database

Jalankan di PowerShell dari folder tempat kamu menyimpan proyek. Jika repo sudah ada, buka folder utamanya dan mulai dari perintah `powershell`.

```powershell
git clone https://github.com/aldzaaa/UAS-Mobile-Praktikum-Refood.git
cd UAS-Mobile-Praktikum-Refood
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -Demo
cd backend
php artisan serve --host=127.0.0.1 --port=8000
```

Script menyiapkan konfigurasi Laravel, menerapkan migrasi SQLite, dan mengisi akun serta katalog demo. Biarkan terminal API tetap terbuka. Buka `http://127.0.0.1:8000/up` untuk mengecek apakah server merespons dengan status `200`.

### 2. Jalankan aplikasi Flutter

Buka terminal kedua di folder utama proyek.

```powershell
cd refood
flutter pub get
flutter run -d windows
```

Aplikasi Windows memakai alamat API `http://127.0.0.1:8000/api`. Masuk dengan salah satu akun di bawah untuk mencoba aplikasi.

## Jalankan di emulator Android

Dengan API masih aktif, nyalakan emulator dari **Device Manager** di Android Studio. Setelah emulator selesai menyala, jalankan dari folder `refood/`.

```powershell
flutter devices
flutter run -d emulator-5554
```

Ganti `emulator-5554` dengan ID yang muncul di `flutter devices`. Aplikasi di emulator memakai alamat API `http://10.0.2.2:8000/api` dan mengakses database yang sama dengan aplikasi Windows.

Lihat [panduan setup lengkap](SETUP.md) untuk penggunaan `composer.phar`, konfigurasi Android SDK, dan langkah saat emulator muncul sebagai `offline`.

Untuk mencoba ReFood pada HP fisik, ikuti [cara membuat dan memasang APK demo](SETUP.md#pasang-apk-demo-di-hp-android).

## Akun demo

| Peran | Email | Sandi |
| --- | --- | --- |
| Pembeli | `customer@refood.com` | `12345678` |
| Penjual 1 | `seller@refood.com` | `12345678` |
| Penjual 2 | `seller2@refood.com` | `12345678` |

Untuk mencoba alur lengkap, pesan **Croissant** dengan akun pembeli. Lalu masuk sebagai Penjual 1 dan buka tab **Pesanan** untuk mengonfirmasi pesanan tersebut. Masuk kembali sebagai pembeli untuk melihat statusnya.

## Struktur dan penyimpanan

| Lokasi | Isi |
| --- | --- |
| [`refood/`](refood/) | Aplikasi Flutter dengan GetX dan Dio. Layar dan layanan API ada di `lib/app/`. |
| [`backend/`](backend/) | API Laravel 12 dengan autentikasi Sanctum, migrasi, dan seeder. |
| [`scripts/setup.ps1`](scripts/setup.ps1) | Setup backend dan data demo melalui PowerShell. |

SQLite menyimpan akun, kategori, produk, stok, dan pesanan di `backend/database/database.sqlite`. Foto produk disimpan di `backend/storage/app/public/foods`. Keduanya dibuat di komputer yang menjalankan backend.

## Pengujian

| Dari folder | Perintah | Yang diperiksa |
| --- | --- | --- |
| `backend/` | `php vendor/bin/phpunit` | Login, profil, foto produk, stok, dan izin pesanan. |
| `refood/` | `flutter analyze` dan `flutter test` | Analisis kode Dart serta tes model dan widget. |

Alur login, perubahan profil, pemesanan, dan pengelolaan status telah diuji di Windows native dan emulator Pixel 7. [Cara mengulang tes integrasi](SETUP.md#database-lama-dan-pengujian).
