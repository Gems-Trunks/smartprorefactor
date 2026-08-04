# HANDOVER MIGRASI — SmartPro → smartprorefactor

> **Baca ini lebih dulu di sesi baru.** Isinya status migrasi dari
> `c:\xamppnew\htdocs\SMARTPRO` ke project ini, apa yang sudah terbukti identik,
> dan apa yang belum selesai.
>
> Aturan produk & teknis tetap di `CLAUDE.md` + `docs/PRD-SmartPro-v3.1.md`.
> Seluk-beluk cetak PDF di `docs/HANDOVER-SESI-BARU.md` + `docs/JSA-CETAK-KONFIGURASI.md`.

Terakhir diperbarui: selesai **Tahap 6 dari 8**.

---

## 0. Aturan paling penting

**`c:\xamppnew\htdocs\SMARTPRO` adalah TITIK PULIH.** Ia masih berjalan penuh dan
menjadi acuan pembanding. **JANGAN diubah, jangan dihapus** sampai project ini
terbukti sepenuhnya menggantikannya di lapangan.

Kalau ada yang meragukan di project ini, jawabannya selalu: **bandingkan dengan
project lama**, jangan menebak.

| | Lama (acuan) | Baru (ini) |
|---|---|---|
| Folder | `htdocs/SMARTPRO` | `htdocs/smartprorefactor` |
| Database | `smartpro` | `smartpro_refactor` |
| URL | `localhost:8000` | `localhost:8001` |

---

## 1. Status: 6 dari 8 tahap selesai

| Tahap | Isi | Status |
|---|---|---|
| 0 | Bekukan pembanding (golden fixture, baseline skema, ekspor data) | SELESAI |
| 1 | Kerangka + seluruh dokumen referensi | SELESAI |
| 2 | Skema DB: 23 migration → 16 | SELESAI |
| 3 | 13 model + 12 service | SELESAI |
| 4 | Cetak PDF → `PdfRenderer` | SELESAI |
| 5 | Controller dipecah + route | SELESAI |
| 6 | 38 view + ganti nama berkas | SELESAI |
| **7** | **Verifikasi paritas manual (telusur alur di browser)** | **BELUM** |
| 8 | Fitur baru (lihat `docs/FITUR-BARU-v4.md`) | 6 dari 6 selesai |

---

## 2. Yang SUDAH TERBUKTI identik (bukan klaim, ada buktinya)

**76 test hijau** (491 assertion) — 78 test project lama dikurangi 2 `ExampleTest`
boilerplate yang sengaja dibuang.

**Keempat PDF identik dengan project lama** — dibandingkan lewat sidik jari sha1
atas teks mentah DAN seluruh koordinat operator penempatan teks:

| Jenis | Dokumen | Halaman |
|---|---|---|
| SOP | `PPA-ADRO-SOP-ICTMD-05` | 6 |
| IK | `PPA-ADRO-IK-ICTMD-08` | 2 |
| SP | `PPA-ADRO-SP-ICTMD-03` | 5 |
| JSA | `PPA-ADRO-JSA-ICTMD-06` | 2 |

**Skema database identik** — 27 tabel, dibandingkan kolom (berurutan) dan
index/FK (sebagai himpunan) terhadap `docs/schema-baseline.sql`.

**52 route** di kedua project. Bedanya hanya yang disengaja: `documents.revisi`
→ `documents.revisions`, plus `login.store`/`register.store` yang dulu tanpa nama.

**Dependency identik** — 119 paket, versi sama persis. Yang paling menentukan
`dompdf/dompdf v3.1.5`; beda versi = tata letak PDF bergeser.

### Cara mengulang verifikasi
Skrip verifikasi ada di folder scratchpad sesi migrasi. Bila hilang, buat ulang
dengan pola berikut (semuanya membaca stream PDF nyata):
1. **Golden fixture**: render 4 dokumen via `PdfRenderer::render()`, ekstrak teks
   per halaman + koordinat `Td`, bandingkan sha1 dengan `tests/fixtures/golden/*.json`.
2. **Skema**: `SHOW CREATE TABLE` semua tabel, buang `AUTO_INCREMENT=<n>`,
   bandingkan kolom berurutan & index sebagai himpunan.

---

## 3. Struktur baru — apa yang berubah dari project lama

### `DocumentController` 1.237 baris → 397 baris

| Sekarang | Isi |
|---|---|
| `DocumentController` (397) | index, create, store, show, edit, saveStep, autosave, uploadAttachment, submit, withdraw, destroy |
| `DocumentPdfController` | pdf, preview |
| `DocumentRevisionController` | published, requestRevision, cancelRevisionB, revisions, makeObsolete, obsolete |
| `DocumentStaffStatusController` | staffStatus |
| `App\Services\Print\PdfRenderer` | seluruh mesin cetak (±400 baris) |
| `App\Services\DocumentWizard` | persistStep, persistRevisionLog, cleanValue, applyUploads, saveParticipants, userPickerCandidates, coAuthorCandidates, userPickerValues |
| `Concerns\AuthorizesDocumentAccess` (trait) | authorizeView, isEditable — dipakai bersama |

### Migration 23 → 16
Tujuh berkas `add_*`/`expand_*` dilebur ke `create_*` induknya. Bentuk akhir
skema **tidak berubah** — dibuktikan lewat diff.

### Nama yang diseragamkan
- `documents.berlaku` → `documents.published`, `documents.revisi` → `documents.revisions`
  (nama route = nama view = nama method, satu banding satu).
- `pdfLogoDataUri()` → `logoDataUri()`, `pdfStampDataUri()` → `approvalStampDataUri()`.
- Prefix C/M pada controller/model **dibatalkan** — memakai nama standar Laravel
  (`DocumentController`, `Document`). Alasan: Eloquent menurunkan nama tabel dari
  nama kelas, jadi `MDocument` akan mencari tabel `m_documents`.

### Test tak lagi butuh refleksi
`PrintLayoutTest` dulu menembus `private` lewat `ReflectionClass` +
`setAccessible(true)` di 4 tempat; sekarang cukup `app(PdfRenderer::class)->render($doc)`.
Sama untuk `CoAuthorCandidateTest` → `app(DocumentWizard::class)->coAuthorCandidates($doc)`.

### CLAUDE.md §3 diperbaiki
Aturan lama menyuruh view dibuat **per jenis dokumen** (`sop/index.blade.php`) —
bertentangan dengan §7 (schema-driven satu sumber) dan dengan implementasi nyata.
Kalau diikuti, view harus diduplikasi tiap jenis dan menambah format dokumen baru
jadi mahal. Sekarang berbunyi: satu set view untuk semua jenis; perbedaan datang
dari schema JSON.

---

## 4. Yang SENGAJA ditinggal

`welcome.blade.php` (277 baris, tak dirujuk — rute `/` mengarah ke
`dashboard`/`login`) · 2 × `ExampleTest.php` · aset duplikat `public/images/`
(`approve1.png`, `approve-stamp1.png`, `logo-web1*.png`, `esd.png`,
`Daftar_Induk_*.xls`) · `database/database.sqlite` (DB memakai MySQL) ·
`smartpro.sql` (dump DB lama) · seluruh `audit_logs` (permintaan pemilik) ·
berkas bukan-project di root project lama (`*.exe`, `*.rar`, `*.tar.xz`).

Sudah diverifikasi: **tak satu pun** dari berkas di atas masih dirujuk `app/`,
`resources/`, `routes/`, `config/`, `database/`, `tests/`, atau `bootstrap/`.

### Aset yang SEMPAT HILANG lalu dikembalikan

Pembersihan `public/images/` di atas terlalu jauh, dan folder tema
`public/soft-ui/` tak pernah ikut disalin — akibatnya **seluruh UI tampil tanpa
CSS**. Yang dikembalikan (sha1 identik dengan project lama):

| Berkas | Dipakai oleh |
|---|---|
| `public/soft-ui/css/soft-ui-dashboard.min.css` | `layouts/app`, `layouts/guest` |
| `public/soft-ui/img/curved-images/curved6.jpg` | latar halaman login |
| `public/images/logo-web.png` | logo sidebar |
| `public/images/logo-webicon.png` | favicon |

### Departemen FWA → FAW-SCM (permintaan pemilik)

Kode `FWA` salah urutan huruf; yang benar **FAW-SCM** (Finance, Accounting &
Warehouse — Supply Chain Management) sesuai lambang resmi 7 departemen PT PPA.
Diganti di `DepartmentSeeder`, database berjalan, dan `docs/data-migrasi.sql`.

Aman dilakukan karena departemen itu **belum punya dokumen maupun user** (0/0),
jadi tak ada nomor dokumen yang berubah. Tanda hubung di dalam kode juga aman:
`DocumentNumberService::seqOf()` hanya membaca digit di AKHIR (`/(\d+)$/`) dan
`doc_number` tak pernah diurai di tempat lain — sudah diperiksa.

> `DepartmentSeeder` me-rename `FWA` LEBIH DULU sebelum `updateOrCreate`. Tanpa
> itu kode baru dianggap departemen baru dan barisnya jadi KEMBAR.
>
> Nama panjangnya (`Finance, Accounting & Warehouse — Supply Chain Management`)
> DIREKA dari singkatannya karena gambar acuan hanya memuat singkatan —
> **mohon dikonfirmasi ke pemilik.** Kode `ICTMD` sengaja TIDAK diubah jadi
> `ICT-MD` walau gambarnya begitu: departemen itu punya 10 dokumen bernomor
> `PPA-ADRO-…-ICTMD-NN`, menggantinya membuat satu seri penomoran terbelah.

Ikon sidebar per departemen diselaraskan dengan lambang resmi tersebut
(`$deptIconMap` di `layouts/app.blade.php`). Bootstrap Icons tak punya ikon
pabrik, jadi PLANT memakai `bi-building-fill-gear` yang paling mendekati.

### Perbedaan yang DISENGAJA dari project lama (bukan paritas)

`resources/views/layouts/guest.blade.php` — panel foto miring di halaman
Login/Daftar. Bawaan tema membuat ~40px terakhir tepi kirinya berubah TEGAK
LURUS alih-alih tetap miring, sehingga fotonya tampak terpotong di dasar
halaman. Sebabnya `.oblique-image` di-skew BALIK (+10deg) terhadap wadahnya, jadi
tepi kirinya menyeberang ke kanan melewati tepi potong `.oblique`; sejak titik
itu yang membentuk garis adalah tepi GAMBAR, bukan tepi miring wadah.
Diperbaiki dengan melebarkan gambar ke kiri (`left:-30%`) agar yang memotong
selalu `.oblique` (sudah `overflow:hidden`). **Cacat ini ADA JUGA di project
lama** — jadi ini perbaikan atas permintaan pemilik, bukan regresi migrasi.

`resources/views/layouts/app.blade.php` — sub-menu sidebar. Tiga perbaikan atas
permintaan pemilik: (1) jarak ke menu induk dilonggarkan, (2) sorot hover/aktif
dinaikkan dari 7%/12% ke 13%/17% + batang oranye di tepi kiri, (3) indentasi
dikecilkan dan diganti garis pemandu vertikal supaya label terpanjang
("Dokumen Departemen", 141px) MUAT tanpa dipotong.

Ikut ketahuan saat itu: aturan `color:#fff !important` untuk pill gradasi tidak
dibatasi `> .nav-item >`, sehingga teks sub-menu aktif ikut memutih — putih di
atas oranye MUDA, nyaris tak terbaca. Sudah dibatasi ke tingkat atas saja.

> Ruang sisa "Dokumen Departemen" tinggal **3px**. Bila sidebar sampai
> memunculkan scrollbar (menu bertambah / layar pendek), lebar muat turun ~15px
> dan label itu akan ter-ellipsis lagi — teks penuhnya tetap terbaca lewat
> tooltip `title`. Bila mau benar-benar aman, pendekkan labelnya.

Ketiganya cacat lama yang juga ada di project lama; inilah tempat-tempat kedua
project kini sengaja BERBEDA tampilannya.

Hanya 4 dari 94 berkas `soft-ui/` yang dibawa: `soft-ui-dashboard.min.css`
**mandiri** — seluruh `url()` di dalamnya berupa data-URI inline, nol
`@font-face`, nol rujukan ke `fonts/` atau `img/`. Jadi 90 sisanya (nucleo font,
25 curved-image, ilustrasi) memang tak terpakai. Ikon, Bootstrap JS, SweetAlert,
dan Alpine diambil dari CDN jsdelivr — sama seperti project lama, jadi aplikasi
**butuh internet**; kandidat perbaikan tersendiri bila PC lapangan offline.

---

## 5. Data yang ikut pindah

Sesuai keputusan pemilik: **1 dokumen per jenis** (4 pilihan + 6 versi lama yang
dirujuk rantai revisi = 10 dokumen), **9 user** (1 per jabatan per departemen),
**5 berkas lampiran**, master data lengkap. **Audit log tidak dibawa.**

Sumbernya `docs/data-migrasi.sql` (DELETE-lalu-INSERT, aman diulang).
Berkas lampiran ada di `storage/app/public/`; `storage:link` sudah dibuat.

---

## 6. SISA PEKERJAAN

### Tahap 7 — verifikasi paritas manual (WAJIB sebelum dipakai)
Test otomatis tak bisa menilai tampilan. Yang harus ditelusuri di browser,
**dibandingkan berdampingan dengan `localhost:8000`**:

1. Login tiap peran; pastikan menu sidebar **persis sama**
   (GL SHE punya "Tinjau Dokumen", GL ICT tidak).
2. Alur penuh SOP: GL buat → kirim → SH tinjau → PJO setujui → Berlaku →
   Ajukan Revisi → langkah Log Revisi → disahkan → versi lama Tidak Berlaku.
3. Alur JSA: peninjau GL SHE/Plant, penyetuju SH/DH dept pembuat, **tanpa**
   lembar catatan revisi dan **tanpa** langkah ke-3.
4. Buka PDF keempat jenis, bandingkan visual dengan project lama.
5. Unggah foto lampiran, pastikan tampil di preview & PDF.
6. Tema gelap, lonceng notifikasi, SweetAlert konfirmasi.

### Tahap 8 — fitur baru

**Fitur 1 — Management Development** (paling berat).
Tugas MD: memeriksa **sistematika penulisan** — keabsahan teks, kebenaran
penyusunan — sebagai tahap SESUDAH ditinjau SH/DH. Perannya **manusia dibantu
AI** (adopsi/edit/tolak); AI tidak pernah memutuskan sendiri.

Pekerjaan intinya: alur 2-slot (`reviewer_id`/`approver_id`) dipecah jadi tabel
tahapan `document_stages` agar jumlah tahap ditentukan schema, bukan kolom tetap.

> **Departemen vs peran — keputusan ini BOLEH DITUNDA.** Atasan belum memberi
> kepastian, dan alur memang tak peduli: yang dibutuhkan hanya jawaban atas
> *"siapa kandidat peninjau MD untuk dokumen ini?"* — dan itu sudah punya satu
> rumah, `DocumentParticipantResolver`.
>
> Karena itu basis pemilihannya dibuat **IZIN `document.review_md`**, bukan
> departemen atau peran langsung. Izin bisa ditempelkan ke apa pun yang nanti
> diputuskan: role `management_development` baru, SH/DH ICTMD, atau orang-orang
> tertentu lintas departemen. Bila keputusan berubah, yang disentuh hanya seeder
> izin — bukan alur, controller, maupun test.
>
> Catatan: departemen **ICTMD sudah bernama "ICT & Management Development"**,
> jadi kemungkinan MD adalah unit di dalamnya, bukan departemen terpisah.
> Tetap tak perlu diputuskan sekarang.

**Fitur 3 — Masukan Non-Staff. SELESAI (3 Agustus 2026).**
Non-Staff **TETAP read-only atas ISI dokumen**: tidak mengedit, tidak mengubah
status, tidak menyetujui. Yang bertambah hanyalah kemampuan menulis **catatan
terpisah**, atas dokumen BERLAKU se-departemennya.

Ini **PENAMBAHAN, bukan pelonggaran** — aturan "Non-Staff READ-ONLY"
(CLAUDE.md §6) tidak berubah maknanya, cukup diperjelas: *read-only atas isi
dokumen; boleh memberi masukan lewat kanal terpisah.*

Yang dibangun: tabel **`document_feedback`** (bukan `document_suggestions`
seperti rencana lama), dua pintu masuk (web + API mobile) lewat satu
`DocumentFeedbackService`, notifikasi ke **SH/DH departemen dokumen** (bukan ke
pembuat: merekalah yang berwenang mengajukan revisi). Rinciannya di
`docs/FITUR-BARU-v4.md` §3–§5.

**Fitur 4 & 5 — Form alasan Ajukan Revisi + adopsi masukan. SELESAI.**
Nol migration baru: alasan menumpang pola `Review` `needs_revision` yang sudah
dipakai penolakan approver, dengan awalan `[Pengaju Revisi]`.

Fitur 2/4/5/6 menyusul. Yang paling murah: **fitur 5 (email)** — cukup tambah
`'mail'` di `DocumentNotification::via()` + method `toMail()`;
`QUEUE_CONNECTION=database` sudah aktif, tinggal menunggu kredensial SMTP dari
IT PPA lalu diisikan ke `.env`.

> Fitur 5 memakai **SMTP milik Laravel sendiri**, BUKAN konektor Gmail/Google.
> Project ini tidak membutuhkan konektor pihak ketiga apa pun. Bila muncul pesan
> soal otorisasi konektor Gmail/Calendar/Drive, abaikan — tak ada kaitannya
> dengan SmartPro.

---

## 7. Hal yang MUDAH salah — jangan diulang

0. **Cache izin spatie SESUDAH impor `data-migrasi.sql`** — jalankan
   `php artisan permission:cache-reset`. SQL itu menulis `permissions`/`roles`/
   `role_has_permissions` secara MENTAH, jadi spatie tak pernah tahu isinya berubah
   dan tetap memakai peta izin lama. Gejalanya menyesatkan: GL kena **403 di
   `/documents/create`** padahal `getAllPermissions()` tetap mencantumkan
   `document.create` (ia membaca DB, cache tidak). Project LAMA mengidap hal yang
   sama — ini warisan, bukan regresi migrasi.
1. **`phpunit.xml`**: `DB_CONNECTION=sqlite` sengaja DINONAKTIFKAN. Test memakai
   MySQL yang sama dengan `.env` + `DatabaseTransactions`, dan bergantung pada
   data hasil seeder. Mengaktifkan sqlite = seluruh test gagal.
2. **`cache.expiration` tanpa index** — sengaja, agar skema identik project lama.
   Templat Laravel baru menambahkannya.
3. **Enum `documents.status`** memuat 3 nilai mati warisan v1/v2 (`submitted`,
   `needs_revision`, `archived`) — dipertahankan demi skema identik. Membuangnya
   = pekerjaan tersendiri setelah paritas terbukti.
4. **`output()` hanya SEKALI** per objek Dompdf. Lebih dari sekali merusak subset
   font, dan test berbasis teks TIDAK menangkapnya.
5. **Zona MERAH** — `JsaPrintLayout`, `ActivityPrintLayout`, 7 blade cetak, dan
   seluruh konstanta di `PdfRenderer` adalah hasil PENGUKURAN. Boleh dipindah
   tempat, **haram diubah isinya**.

---

## 8. Perintah harian

```bash
php artisan test                    # wajib 131 hijau
php artisan serve --port=8001       # project baru
php artisan migrate:fresh --seed    # AMAN: DB smartpro_refactor saja
php artisan smartpro:renew --force  # kosongkan data operasional, sisakan konfigurasi
```

**Akun uji** (kata sandi seeder `password`, login pakai NRP):
`GL-0001` Group Leader ICTMD · `SH-0001` Section Head ICTMD ·
`PJO-0001` PJO (tanpa departemen) · `GLSHE-0001` Group Leader SHE (bisa tinjau JSA).
