# Panduan Menghubungkan SmartPro Web ke Aplikasi Mobile (Flutter)

> Untuk pengembang yang **belum pernah memakai Flutter/Dart sama sekali**.
> Ditulis sejajar dengan cara kita memasang Laravel: pasang alat dasar dulu,
> baru pasang project.
>
> Aplikasi mobile: `c:\xamppnew\htdocs\smartpro-master` (nama paket: `prowork`).

---

## 0. BACA INI DULU — apa yang sebenarnya kita hadapi

Sebelum satu perintah pun dijalankan, ada tiga kenyataan yang menentukan
seluruh rencana. Ketiganya hasil pemeriksaan kode, bukan dugaan.

### (a) Aplikasi mobile itu menunjuk ke server LAIN yang sudah hidup

`lib/config/api_config.dart`:

```dart
static const String host = 'https://www.proworkppa.com';
static const String apiUrl = '$host/api';
static const String publicUrl = '$host/public/public';
```

Jadi aplikasi ini **sudah punya backend sendiri** di `proworkppa.com`. Ia bukan
aplikasi kosong yang tinggal diarahkan ke XAMPP kita.

### (b) SmartPro (web ini) BELUM punya API sama sekali

- `routes/api.php` **tidak ada**.
- `php artisan route:list --path=api` → **nol rute**.
- `composer.json` **tidak memuat** Sanctum / Passport / JWT, padahal aplikasi
  mobile mengirim `Authorization: Bearer <token>`.

Artinya: menghubungkan keduanya **bukan mengubah satu baris alamat**. Sisi
Laravel harus dibangun dulu dari nol.

### (c) Kosakata kedua aplikasi BERBEDA

| | Aplikasi mobile (`prowork`) | Web ini (`smartprorefactor`) |
|---|---|---|
| Departemen | COE, ENGINEERING, FALOG, HCGA, PLANT, PRODUKSI, SHE (+aset OPD) | SHE, PLANT, HCGA, **FAW-SCM**, **ICTMD**, PRODUKSI, ENGINEERING |
| Jenis dokumen | sop, ik, sp, jsa, **px, fk**, bap, ibpr, msds, memo, memoInternal, kebijakan, poster, instruksiKTT, mocmprp, sertifikatSIO | **hanya SOP, IK, SP, JSA** |
| Sifat | **PEMBACA** dokumen terbit (telusur + buka PDF) | **PEMBUAT** dokumen + alur persetujuan |

`COE` dan `OPD` tak ada padanannya di web; `FALOG` kemungkinan = `FAW-SCM`
(dulu memang ber-alias FALOG). Sebaliknya belasan jenis dokumen di mobile tak
pernah ada di web.

### (d) Slot masukan Non-Staff — KOREKSI

Klaim saya sebelumnya ("tak ada satu pun layar masukan") **KELIRU**. Slot itu
ADA, hanya saja saya mencarinya dengan kata kunci yang salah — namanya
**Report**, bukan comment/masukan/saran.

Alurnya: **tahan (long-press) sebuah dokumen → muncul "Open PDF" dan
"Report SOP" → Report itulah form masukannya.**

Kontraknya (`lib/PRODUKSI/report.dart` + `lib/partial/ReportList.dart`):

```
POST /api/reportProduksi
  { doc_name, doc_number, name, nrp, departemen, isi_report }

GET  /api/reportProduksi/{nrp}
  → [ { report_number, doc_name, name, isi_report, status, feedback } ]
```

Dua hal penting dari kontrak itu:

1. Sudah ada kolom **`status`** dan **`feedback`** — artinya rancangan aslinya
   memang mengandaikan masukan itu DIBALAS. Ini modal bagus untuk rencana
   nomor 3 & 5 Anda.
2. **Batasannya besar**: `onLongPress` hanya terpasang di departemen
   **PRODUKSI** (`sopPRODUKSI.dart`, `spPRODUKSI.dart`). Enam departemen lain —
   SHE, COE, PLANT, HCGA, FALOG, ENGINEERING — **nol layar** punya pemicunya.
   Jadi yang perlu dikerjakan bukan membuat dari nol, melainkan **meratakan**
   fitur yang sudah ada ke semua departemen dan jenis dokumen.

### (e) Pemetaan kosakata — DIKONFIRMASI pemilik

| Mobile | SmartPro |
|---|---|
| `COE` | `ICTMD` |
| `FALOG` | `FAW-SCM` |

Dan keputusan besarnya: **`proworkppa.com` akan DIGANTI oleh SmartPro.** Seluruh
jenis dokumen lain (memo, MSDS, instruksi KTT, FK, PX, dll.) nantinya ikut
ditampung SmartPro lewat fitur unggah yang akan dibuat.

> Ini justru **menguatkan** keputusan API bersih di §D3. Kalau nanti belasan
> jenis dokumen itu masuk, API berbentuk `?type=…` cukup menambah schema —
> sedangkan kontrak lama gaya `sopShe`/`ikCoe` akan menuntut rute baru terus
> menerus.

### Kesimpulan bagian 0

Pekerjaan nomor 1 sebenarnya terdiri dari **dua hal terpisah**:

1. **Memasang Flutter & menjalankan aplikasi di HP** — murni soal alat, bisa
   dikerjakan sekarang (Bagian A–C). Aplikasinya akan langsung jalan memakai
   data dari `proworkppa.com`.
2. **Menyambungkan ke XAMPP** — butuh membangun API di Laravel dan menyamakan
   kosakata (Bagian D). Ini pekerjaan besar dan butuh keputusan Anda dulu.

---

## Bagian A — Memasang Flutter (sekali seumur project)

Analoginya dengan Laravel:

| Laravel | Flutter |
|---|---|
| PHP | **Dart** (sudah menyatu di dalam Flutter, tak dipasang terpisah) |
| Composer | **pub** (sudah menyatu, dipanggil `flutter pub`) |
| XAMPP | **Android SDK** (buat menjalankan/memasang ke HP) |
| `composer install` | `flutter pub get` |
| `php artisan serve` | `flutter run` |

Yang sudah ada di komputer Anda (saya periksa): **Git**, **PHP**, **Composer**.
Yang belum: **Flutter**, **JDK**, **Android SDK**.

### A1. Unduh Flutter SDK

1. Buka <https://docs.flutter.dev/get-started/install/windows/mobile>
2. Unduh **Flutter SDK stable terbaru** (file `.zip`, ±1 GB).

> Aplikasi ini menuntut Dart `^3.9.2` (lihat `pubspec.yaml`), jadi ambil yang
> stable terbaru — Flutter lama akan ditolak saat `flutter pub get`.

### A2. Ekstrak ke lokasi yang benar

Ekstrak ke: **`C:\src\flutter`**

Aturan penting:
- **JANGAN** taruh di `C:\Program Files\...` — butuh hak admin, Flutter gagal.
- **JANGAN** ada spasi atau karakter aneh di path.
- **JANGAN** di dalam `htdocs` — ini bukan berkas web.

Setelah ekstrak, harus ada `C:\src\flutter\bin\flutter.bat`.

### A3. Daftarkan ke PATH

1. Tekan Windows → ketik **"environment variables"** → *Edit the system
   environment variables*.
2. Tombol **Environment Variables…**
3. Di kotak **User variables** (atas), pilih **Path** → **Edit** → **New**
4. Isi: `C:\src\flutter\bin`
5. **OK** di semua jendela.
6. **Tutup semua terminal, buka yang baru** (PATH hanya terbaca saat terminal
   dibuka).

Uji:

```powershell
flutter --version
```

Kalau muncul versi Flutter + Dart, berhasil. Kalau *"not recognized"*, PATH-nya
belum benar atau terminal belum dibuka ulang.

### A4. Pasang Android Studio (untuk Android SDK)

Flutter tak bisa memasang aplikasi ke HP tanpa Android SDK.

1. Unduh dari <https://developer.android.com/studio> lalu pasang.
2. Buka Android Studio → wizard **Setup** pertama → pilih **Standard** →
   biarkan mengunduh (Android SDK, platform-tools, emulator). Butuh beberapa GB.
3. Setelah selesai: menu **More Actions** → **SDK Manager** →
   tab **SDK Tools** → centang **Android SDK Command-line Tools (latest)** →
   **Apply**.

> Langkah 3 sering terlewat, padahal `flutter doctor` akan protes tanpa itu.

### A5. Setujui lisensi Android

```powershell
flutter doctor --android-licenses
```

Tekan `y` sampai habis.

### A6. Periksa kesehatan

```powershell
flutter doctor
```

Yang **wajib** centang hijau:
- `[√] Flutter`
- `[√] Android toolchain`

Yang **boleh** merah dan diabaikan (kita tak memakainya):
- Visual Studio (itu untuk aplikasi Windows desktop)
- Xcode (hanya ada di macOS)
- Chrome (untuk Flutter web; Chrome Anda terpasang tapi tak terdaftar di PATH —
  tidak masalah)

Kalau JDK bermasalah, arahkan ke JDK bawaan Android Studio:

```powershell
flutter config --jdk-dir="C:\Program Files\Android\Android Studio\jbr"
```

---

## Bagian B — Menjalankan aplikasi di HP Anda

### B1. Siapkan HP (Android)

1. **Settings → About phone** → ketuk **Build number** **7 kali** sampai muncul
   *"You are now a developer"*.
2. Kembali → **System → Developer options** → nyalakan **USB debugging**.
3. Colok HP ke PC pakai kabel USB (kabel harus yang bisa data, bukan cas saja).
4. Di HP muncul dialog **"Allow USB debugging?"** → centang *Always allow* →
   **OK**.

### B2. Pastikan terdeteksi

```powershell
flutter devices
```

HP Anda harus muncul di daftar. Kalau tidak:
- coba port USB lain / kabel lain,
- di HP ganti mode USB dari *Charging only* ke **File transfer (MTP)**.

### B3. Ambil dependensi & jalankan

```powershell
cd c:\xamppnew\htdocs\smartpro-master
flutter pub get
flutter run
```

`flutter pub get` = padanan `composer install`.
`flutter run` akan meng-compile lalu memasang aplikasi ke HP. **Kompilasi
pertama lama** (5–15 menit) karena Gradle mengunduh banyak hal — normal.

### B4. Kalau ingin file APK (pasang tanpa kabel)

```powershell
flutter build apk --release
```

Hasilnya: `build\app\outputs\flutter-apk\app-release.apk`

Kirim file itu ke HP (WhatsApp/Drive/kabel), lalu buka di HP. Android akan minta
izin **"Install unknown apps"** — izinkan untuk aplikasi pengirimnya.

> Pada tahap ini aplikasi **sudah jalan** dan menampilkan data dari
> `proworkppa.com`. Belum ada hubungannya dengan XAMPP Anda.

---

## Bagian C — Mengarahkan aplikasi ke XAMPP (server lokal)

Berlaku **setelah** API di Bagian D dibangun. Dicatat di sini supaya lengkap.

### C1. Samakan jaringan

HP dan PC **wajib** di Wi-Fi yang sama.

### C2. Cari alamat IP PC

```powershell
ipconfig
```

Ambil **IPv4 Address** pada adapter Wi-Fi, misalnya `192.168.1.10`.
`localhost` / `127.0.0.1` **TIDAK BISA** dipakai dari HP — di HP itu menunjuk ke
HP itu sendiri.

### C3. Jalankan Laravel agar bisa diakses dari luar

```powershell
php artisan serve --host=0.0.0.0 --port=8001
```

`--host=0.0.0.0` itu **wajib**. Tanpa itu Laravel hanya mendengar dari PC
sendiri dan HP akan selalu gagal terhubung.

### C4. Izinkan lewat Windows Firewall

Saat pertama kali, Windows akan bertanya — pilih **Allow access** untuk jaringan
**Private**. Kalau terlanjur ter-block, buka *Windows Defender Firewall →
Advanced settings → Inbound Rules → New Rule → Port → TCP 8001 → Allow*.

### C5. Uji dari HP

Buka browser di HP: `http://192.168.1.10:8001` → harus muncul halaman login
SmartPro. **Kalau langkah ini gagal, jangan lanjut** — pasti gagal juga di
aplikasi.

### C6. Ubah alamat di aplikasi

`lib/config/api_config.dart`:

```dart
static const String host = 'http://192.168.1.10:8001';
```

### C7. GOTCHA WAJIB — Android memblokir HTTP polos

Android 9+ menolak `http://` (tanpa S). `AndroidManifest.xml` aplikasi ini
**hanya** punya izin `INTERNET`, **belum** punya `usesCleartextTraffic`.

Tambahkan di `android/app/src/main/AndroidManifest.xml`, pada tag
`<application …>`:

```xml
<application
    android:usesCleartextTraffic="true"
    ... >
```

Tanpa ini, setiap permintaan ke XAMPP akan gagal **tanpa pesan jelas** — hanya
"connection failed". Ini penyebab paling sering orang menyerah di tahap ini.

> Setelah pindah ke server sungguhan ber-HTTPS, **hapus lagi** baris itu.

---

## Bagian D — API yang harus dibangun di Laravel

Ini inti pekerjaannya. Aplikasi mobile mengharapkan kontrak berikut.

### D1. Autentikasi

```
POST /api/login     body: nrp, password
                    → { "token": "...", "user": { "id", "nama", "departemen", "nrp", "role" } }
POST /api/logout    header: Authorization: Bearer <token>
```

Catatan penting: kunci JSON-nya **`nama`** dan **`departemen`** (Indonesia),
sedangkan model `User` kita memakai `name` dan relasi `department`. Jadi perlu
API Resource yang memetakan ulang — jangan kirim model mentah.

Perlu memasang **Laravel Sanctum**:

```powershell
composer require laravel/sanctum
php artisan install:api
```

`install:api` sekaligus membuat `routes/api.php` dan migration tabel
`personal_access_tokens`. **Tunggu persetujuan sebelum dijalankan** — ia
menambah tabel baru (CLAUDE.md §4).

### D2. Daftar dokumen

Pola: `GET /api/{jenis}{Dept}` → `{ "data": [ … ] }`, tiap baris memuat
`judul_sop` (dipakai fitur pencarian di aplikasi).

Contoh yang dipanggil aplikasi: `sopShe`, `ikCoe`, `jsaPlant`, `spFalog`,
`pxHcga`, `fkEngineering`, … — **±60 endpoint**, satu untuk tiap kombinasi
jenis × departemen.

### D3. KEPUTUSAN YANG DIAMBIL (31 Juli 2026)

**Aplikasi mobile di-FORK dan disesuaikan; Laravel menyediakan API bersih.**

Alasannya BUKAN "supaya web tak tersentuh" — itu keliru. Web ini nol API, jadi
Laravel tetap bertambah banyak apa pun pilihannya; yang berbeda hanya bentuk
URL-nya. Alasan sebenarnya:

1. Aplikasi mobile adalah pembaca untuk **sistem lain**. Departemen `COE`/`OPD`
   dan belasan jenis dokumen (bap, msds, memo, poster, …) tak pernah ada di
   SmartPro. Meniru kosakata itu berarti mewarisi konsep yang tak kita punya.
2. `proworkppa.com` masih dipakai; fork membuat penggunanya tak terganggu.
3. 75 layar daftar itu sebenarnya SATU layar yang sama (terbukti: `sopSHE.dart`
   vs `sopCOE.dart` beda 4 baris). Fork memungkinkan dirampingkan drastis.

**Aturan pelaksanaannya:**

- `htdocs\smartpro-master` milik senior = **TITIK PULIH, jangan disunting**.
  Salin dulu ke project terpisah (mis. `htdocs\smartpro-mobile`).
- Perubahan di Laravel harus **MURNI TAMBAHAN**: berkas baru saja, tanpa
  menyentuh controller/view/rute/test yang sudah ada. Dengan begitu paritas PDF
  dan 76 test tetap utuh.

Status: **Sanctum `^4.3` terpasang, migration `personal_access_tokens` sudah
dijalankan, 76 test tetap hijau.**

### D3b. Dua pilihan yang sempat dipertimbangkan (arsip)

**Pilihan 1 — Laravel meniru kontrak lama (aplikasi mobile tak disentuh)**

- Buat ±60 rute `sopShe`, `ikCoe`, … di `routes/api.php`.
- Bagus: aplikasi mobile sama sekali tak diubah, tak perlu compile ulang.
- Buruk: **melanggar CLAUDE.md §3/§7** (schema-driven, satu rute untuk semua
  jenis). Menambah jenis dokumen baru berarti menambah rute lagi — persis
  penyakit yang kita berantas saat refactor. Dan belasan jenis dokumen mobile
  (bap, msds, memo, …) tak punya datanya di web, jadi tetap harus kosong.

**Pilihan 2 — API bersih, aplikasi mobile menyesuaikan (SARAN SAYA)**

```
GET /api/documents?type=SOP&department=SHE&status=published
GET /api/documents/{id}
GET /api/documents/{id}/pdf
```

- Bagus: sejalan dengan arsitektur schema-driven; menambah jenis dokumen
  **tidak** menambah rute. Jauh lebih sedikit kode dan test.
- Buruk: `lib/` aplikasi mobile harus disunting (kira-kira 60 berkas layar
  dirampingkan jadi beberapa saja) lalu di-compile ulang.

Saya menyarankan **Pilihan 2**, dan sebaiknya dibicarakan dengan senior pembuat
aplikasinya — karena `proworkppa.com` tampaknya masih dipakai, mengubah aplikasi
bisa berdampak ke pengguna yang sudah ada.

> Koreksi atas arsip di atas: kekhawatiran "Pilihan 1 butuh 60 rute" itu
> KELIRU. Slug `sopShe`/`ikCoe` berpola `{jenis}{Dept}` yang bisa diurai, jadi
> satu rute berparameter sudah cukup. Pilihan 1 gugur bukan karena mahal, tapi
> karena memaksa kita mewarisi kosakata sistem lain (lihat D3).

### D4. Sisa pertanyaan setelah keputusan fork

Karena API kita rancang sendiri, pertanyaan soal `views`, `file_sop`, dan
pemetaan `COE`/`OPD` menjadi GUGUR — kita memakai 7 departemen dan 4 jenis
dokumen milik SmartPro sendiri. Yang masih perlu dijawab tinggal:

1. Nama & lokasi project fork-nya — usul: `htdocs\smartpro-mobile`.
2. Apakah aplikasi mobile ini menggantikan peran proworkppa.com bagi pengguna
   PT PPA, atau berdampingan? (Menentukan apakah jenis dokumen di luar
   SOP/IK/SP/JSA perlu ikut dipikirkan nanti.)

---

---

## Bagian E — Kemajuan pembangunan API

### Milestone 1 — LOGIN (SELESAI)

Berkas BARU:
- `routes/api.php`
- `app/Http/Controllers/Api/AuthController.php`
- `app/Http/Requests/Api/LoginRequest.php`
- `app/Http/Resources/UserResource.php`
- `tests/Feature/Api/AuthApiTest.php`

Sisipan kecil (2 baris):
- `bootstrap/app.php` — mendaftarkan `api:` pada `withRouting`
- `app/Models/User.php` — trait `HasApiTokens`

Nol berkas web yang berubah perilakunya. **83 test hijau** (76 lama + 7 baru).

```
POST /api/login    { nrp, password }
     → { token, user: { id, nrp, nama, departemen, departemen_nama,
                        role, role_label, foto } }
POST /api/logout   (Bearer)  → mencabut token perangkat ini saja
GET  /api/me       (Bearer)  → memastikan token masih berlaku
```

Sudah diuji sungguhan lewat `http://10.7.110.105:8001`:

| Uji | Hasil |
|---|---|
| Login benar | 200 + token |
| Sandi salah / NRP tak ada | 401, **pesan identik** (tak bisa dipakai menebak NRP) |
| Akun `pending` | 403 |
| Field kosong | 422, pesan Indonesia |
| `/me` tanpa token | 401 |
| Token bekas logout | 401 |
| 7 percobaan sandi beruntun | 429 (rem 6/menit, CLAUDE.md §15) |

### Milestone 2 — DAFTAR DOKUMEN & PDF (SELESAI)

`GET /api/documents?type=&department=` · `GET /api/documents/{id}` ·
`GET /api/files/{jenis}/{berkas}`. Layar generik `lib/layar/daftar_dokumen.dart`
dan `lib/layar/lihat_pdf.dart` menggantikan 84 berkas per-departemen.

### Milestone 3 — MASUKAN NON-STAFF (SELESAI)

```
POST /api/documents/{id}/masukan   { isi }   → 201 { data: {...} }
GET  /api/masukan                            → riwayat masukan SAYA
```

Menggantikan kontrak lama `POST /api/reportProduksi` +
`GET /api/reportProduksi/{nrp}`. Dua perbedaan yang disengaja:

1. **Pengirim diambil dari TOKEN**, bukan dari badan permintaan. Kontrak lama
   mengirim `name`/`nrp`/`departemen` dari HP — artinya siapa pun bisa mengaku
   sebagai orang lain hanya dengan menyunting badan permintaan.
2. **Riwayat tak lagi disaring lewat NRP di URL.** `…/reportProduksi/{nrp}`
   membuat masukan orang lain terbaca hanya dengan mengganti angka.

Berkas mobile:

| Berkas | Peran |
|---|---|
| `lib/layar/beri_masukan.dart` | **BARU** — form kirim (generik 7 departemen) |
| `lib/layar/masukan_saya.dart` | **BARU** — riwayat + status + balasan |
| `lib/layar/daftar_dokumen.dart` | tahan dokumen → "Buka PDF" / "Beri Masukan" |
| `lib/api_client.dart` | `kirimJson()` (POST ber-token, pesan galat Laravel) |
| `lib/config/api_config.dart` | `kirimMasukan(id)`, `masukanSaya` |
| `lib/main.dart`, `lib/partial/DrawerScreen.dart` | `/reportList` → `/masukan` |

Menu "Beri Masukan" hanya muncul bila `role == 'staff'` (prefs) — peran lain
ditolak server dengan 403, jadi tak ada gunanya disodori menu yang pasti gagal.

**Dua berkas jadi MATI dan menunggu izin dihapus** (CLAUDE.md §4):
`lib/PRODUKSI/report.dart` dan `lib/partial/ReportList.dart`. Keduanya masih
menunjuk `proworkppa.com` dan tak lagi dirujuk siapa pun.

**Cacat lama yang ikut ketahuan & diperbaiki:** `lib/INFORMASI/homeINFORMASI.dart`
kehilangan satu koma saat blok SOP dikomentari, sehingga **seluruh aplikasi
gagal dikompilasi** (`flutter analyze` → `Expected to find ','`). Setelah
diperbaiki: **0 error, 0 warning** (sisanya lint gaya penamaan berkas lama).

---

## Ringkasan urutan kerja

| # | Langkah | Bisa dikerjakan sekarang? |
|---|---|---|
| 1 | Pasang Flutter + Android Studio (Bagian A) | **Ya** |
| 2 | Jalankan aplikasi di HP (Bagian B) | **Ya** — memakai data proworkppa.com |
| 3 | Jawab 4 pertanyaan D4 | Perlu Anda & senior |
| 4 | Pasang Sanctum + bangun API (Bagian D) | Setelah #3 disetujui |
| 5 | Arahkan aplikasi ke XAMPP (Bagian C) | Setelah #4 |

Kerjakan **1 dan 2 dulu**. Keduanya tak menyentuh SmartPro sama sekali, jadi nol
risiko — dan Anda akan langsung melihat aplikasinya hidup di HP.
