# Cuti GL pada pembuat tambahan · bersih-bersih teks · dua widget dashboard

## Context

Fitur v4 §3–§6 sudah selesai dan 131 test hijau. Pemakaian nyata memunculkan
empat hal.

**Satu celah alur.** Pembuat tambahan ada untuk SATU tujuan: bila pembuat utama
tak bisa meneruskan, pembuat kedua membuka "Dokumen Saya" dan melanjutkan
pengisian. Tapi daftar kandidatnya tak pernah melihat jadwal — GL yang sedang
cuti tetap ditawarkan sebagai cadangan, padahal justru dialah yang tak bisa
mengambil alih. Cadangan yang sedang cuti bukan cadangan.

**Dua teks yang salah atau berlebih.** Label JSA berbunyi "Ditinjau Oleh
(DH/SH)" padahal peninjau JSA adalah **GL SHE & Plant** (docs/aturan-alur-v2.md)
— keterangannya keliru di JSA, meski benar di SOP. Dan legenda ketersediaan
memuat dua baris yang tak dibaca siapa pun.

**Ruang kosong di dashboard.** Sesudah kartu "Ketersediaan Saya" masuk ke kolom
kiri, kolom kiri jadi tinggi sementara Log Aktivitas di kanan hanya berisi 6–7
baris. Bagi GL dan SH tersisa celah besar. Diminta mengisinya dengan widget yang
BERBEDA per jabatan.

---

## 1 — Cuti menarik seseorang dari daftar pembuat tambahan

Aturannya dibuat sama persis dengan peninjau (CLAUDE.md §6), termasuk
pengecualiannya:

- **Sedang cuti/off/dinas luar hari ini → tak muncul sebagai kandidat baru.**
- **Yang SUDAH tercatat pada dokumen ini tetap muncul.** Ini bukan kelonggaran,
  melainkan keharusan: `DocumentWizard::saveParticipants()` menghapus lalu
  menulis ulang seluruh pembuat tambahan, disaring dengan daftar kandidat.
  Tanpa pengecualian ini, GL yang mengajukan cuti SESUDAH ditunjuk akan lenyap
  namanya dari baris "Dibuat Oleh" di halaman pengesahan pada penyimpanan
  berikutnya — diam-diam, tanpa ada yang menyentuh kolomnya.
- Batas 2 dokumen **tidak** berlaku di sini; ia mengukur beban peninjauan.

| Berkas | Perubahan |
|---|---|
| `app/Services/ReviewerAvailability.php` | `untukPicker()` ikut menghitung `pembuat_tambahan` (komentarnya sekarang menyatakan sebaliknya — diperbarui). Hanya `off` yang dibaca untuk key itu. |
| `app/Services/DocumentWizard.php` | `coAuthorCandidates()` membuang yang sedang off, kecuali yang sudah tercatat pada dokumen ini. Dipakai dropdown DAN penyimpanan, jadi keduanya mustahil berbeda. |
| `resources/views/documents/fields/_user_picker.blade.php` | Opsi dropdown yang tetap ditahan diberi keterangan "· sedang cuti" supaya GL tahu sebabnya. |

Pemakaian ulang: `UserOffDay::scopeAktifPada()` dan `ReviewerAvailability::untuk()`
sudah ada — tak ada logika tanggal baru yang ditulis.

---

## 2 — Label peninjau JSA

`database/seeders/DocumentTypeSeeder.php:96` — `'Ditinjau Oleh (DH/SH)'` →
`'Ditinjau Oleh'`, **hanya di `jsaSchema()`**. SOP/IK/SP (baris 268, 259) tak
disentuh: di sana peninjaunya memang DH/SH.

Schema tersimpan di `document_types.schema_json`, jadi perlu
`php artisan db:seed --class=DocumentTypeSeeder`. Seeder memakai
`updateOrCreate` — tak ada data yang dihapus.

---

## 3 — Legenda ketersediaan

Hapus dua baris dari `resources/views/partials/_ketersediaan.blade.php`:
"kantor tutup" (beserta kotak warnanya) dan "klik tanggal untuk mengajukan off".
Hapus baris "kantor tutup" yang sama dari
`resources/views/documents/fields/_papan-ketersediaan.blade.php`.

Sel hari tutup tetap diredupkan dan `title`-nya tetap berbunyi "Akhir pekan" /
"Libur nasional" — yang hilang hanya legendanya. Perilaku klik-tanggal tetap
jalan; tooltip tiap sel sudah mengatakannya.

---

## 4 — Dua widget dashboard

Ditempatkan di **kolom kanan, di bawah Log Aktivitas** — persis celah yang
dikeluhkan. Log Aktivitas melepas `h-100` (kalau tidak, ia memuai dan celahnya
cuma berpindah) dan turun ke 5 baris untuk semua peran.

Pembagian per jabatan:

| Jabatan | Widget |
|---|---|
| GL | Menunggu di Meja (dokumen buatannya + yang ia bantu susun) |
| SH/DH | Menunggu di Meja (sedepartemen) + Masukan Lapangan (belum ditindak) |
| PJO / Admin | Menunggu di Meja (7 departemen) |
| Non-Staff | Masukan Saya (kiriman sendiri + balasannya) |

### Arah desain

Tiga kartu akan berdiri di kolom yang sama, jadi masing-masing **bentuknya
menyatakan isinya** — bukan tiga daftar yang seragam:

- Log Aktivitas = **garis waktu** (peristiwa yang sudah lewat) — sudah ada.
- Menunggu di Meja = **rel kemajuan** (posisi dalam perjalanan).
- Masukan Lapangan = **kutipan** (suara orang).

Palet, radius, bayangan, dan ikon tetap Soft UI yang terkunci (CLAUDE.md §13);
tak ada warna atau bentuk baru yang diperkenalkan.

**Menunggu di Meja.** Yang layak diingat dari kartu ini bukan daftarnya
melainkan **umur** — berapa lama sebuah dokumen diam. Karena itu tiap baris
dipimpin rel bersegmen (Dibuat → Ditinjau → MD → Disetujui) yang terisi sampai
tahap sekarang, dengan angka umur di ujung kanan yang menghangat sendiri:
≤2 hari abu-abu, 3–6 hari `--su-warn`, ≥7 hari `--su-danger`. Rel itulah yang
menjawab "di meja siapa" secara ruang, dan ia khas dokumen mutu — bukan pola
kartu umum. Segmen MD hanya muncul bila `Document::perluTinjauanMd()` benar
(saat ini SOP), sehingga rel JSA tak pernah memajang tahap yang tak dilaluinya.

```
┌─ Menunggu di Meja ─────────── 3 ─┐
│ ▬▬▬▬▬▬▬▬▬▬▬▭▭▭▭▭▭▭▭      7 hari  │
│ PPA-ADRO-SOP-ICTMD-03            │
│ Ditinjau · Budi Santoso          │
│                                  │
│ ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▭▭      1 hari │
│ PPA-ADRO-IK-ICTMD-01             │
│ Disetujui · Rina Wijaya          │
└──────────────────────────────────┘
```

**Masukan Lapangan.** Isinya kalimat orang lapangan, jadi ia ditampilkan
sebagaimana kalimat: kutipan pendek dengan tanda kutip gantung, atribusi di
bawahnya (nama · nomor dokumen · umur). Bagi SH/DH tiap baris menautkan ke
halaman dokumen tempat form balasan sudah ada (`_masukan-list`) — tak ada jalur
tindakan baru yang dibuat. Bagi Non-Staff, balasan SH/DH muncul menjorok di
bawah kutipannya, membentuk percakapan dua giliran; inilah pertama kalinya
status masukan terbaca **di web** (selama ini hanya di mobile).

Keduanya punya keadaan kosong yang mengarahkan, bukan sekadar "tidak ada data".

### Berkas

| Berkas | Perubahan |
|---|---|
| `app/Http/Controllers/DashboardController.php` | Query `$menungguDiMeja` (lingkup per jabatan; pemegang = `reviewer`/`approver`, tahap MD = kolam tanpa nama) dan `$masukanWidget`. Lingkup GL memakai pola yang sama dengan `DocumentController::index()` — buatannya **atau** ia tercatat sebagai penyusun. |
| `resources/views/partials/_widget-meja.blade.php` | baru |
| `resources/views/partials/_widget-masukan.blade.php` | baru |
| `resources/views/dashboard.blade.php` | Kolom kanan: Log Aktivitas tanpa `h-100` + dua widget; gaya `.pp-rail`, `.pp-umur`, `.pp-kutip` di `@push('styles')` yang sudah ada. |

Pemakaian ulang: `DocumentFeedback::scopeBelumDitindak()`, `Document::statusLabel()`,
`Document::displayNumber()`, `Document::perluTinjauanMd()`. Nol migration, nol
paket baru.

---

## Verifikasi

Test baru (`CoAuthorCandidateTest`, `DashboardWidgetTest`):

1. GL sedang cuti **tidak** muncul di `coAuthorCandidates()`.
2. GL yang sudah tercatat lalu mengajukan cuti **tetap** muncul, dan namanya
   **tidak hilang** sesudah dokumen disimpan ulang.
3. Kartu "Menunggu di Meja" milik GL memuat dokumennya sendiri dan **tidak**
   memuat dokumen GL lain sedepartemen.
4. Widget Masukan SH hanya memuat masukan departemennya sendiri; Non-Staff
   melihat kirimannya sendiri beserta balasan.

Telusur manual:

1. `php artisan db:seed --class=DocumentTypeSeeder`, lalu buka wizard JSA →
   label berbunyi "Ditinjau Oleh" (SOP tetap "(DH/SH)").
2. `php artisan test` — 131 hijau + test baru.
3. Dashboard GL, SH, PJO, dan Non-Staff diperiksa satu per satu dengan me-render
   HTML-nya: kolom kanan terisi, tak ada kartu kosong yang memuai, umur & warna
   rel benar untuk dokumen yang sengaja dibuat berumur 1 / 5 / 9 hari.
4. Kartu ketersediaan: legenda tinggal dua entri, klik tanggal tetap membuka
   modal.
5. Tema gelap + lebar HP diperiksa untuk kedua widget baru.
