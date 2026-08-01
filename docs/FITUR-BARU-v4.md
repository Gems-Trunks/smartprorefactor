# Fitur Baru SmartPro v4 — Daftar Permintaan Pemilik

> Dibuat 1 Agustus 2026. **Sumber kebenaran untuk fitur yang belum dikerjakan.**
> Aturan teknis tetap di `CLAUDE.md`, status migrasi di `HANDOVER-MIGRASI.md`,
> integrasi mobile di `docs/PANDUAN-FLUTTER-MOBILE.md`.
>
> Pemilik tak perlu mengingatkan ulang — semuanya tercatat di sini.

## Status

| # | Fitur | Status |
|---|---|---|
| 1 | Integrasi aplikasi mobile ↔ SmartPro lewat API | **Sebagian** — login, daftar dokumen, PDF sudah jalan |
| 2 | Role **Management Development** (peninjau kedua) | Belum |
| 3 | Masukan Non-Staff (mobile **dan web**) | Belum |
| 4 | Form alasan saat Ajukan Revisi | Belum |
| 5 | Revisi SH bisa mengadopsi masukan Non-Staff | Belum |

---

## 2. Management Development (MD) — peninjau kedua

### Tugasnya
Memeriksa **sistematika penulisan**: typo, salah tulis, kalimat tak sesuai —
segala yang berkaitan dengan cara penulisan.

Bedakan dengan peninjau pertama (SH/DH), yang memeriksa **substansi**: apakah
sudah sesuai konteks, definisinya benar, langkahnya lengkap, aktivitasnya tepat
dan saling berkorelasi.

### Posisinya di alur
Tahap **tambahan** SESUDAH ditinjau SH/DH, SEBELUM masuk ke PJO.

```
GL buat → SH/DH tinjau (AI: substansi) → MD tinjau (AI: penulisan) → PJO setujui → Berlaku
```

### Aturan yang sudah ditetapkan pemilik
- **SATU akun MD BERSAMA**, dipakai siapa pun di departemen itu. Bukan akun
  pribadi. Karena itu tak ada urusan cuti/berhalangan — selalu ada yang bisa
  masuk.
- **TIDAK dipilih lewat dropdown** — bukan peserta yang ditunjuk per dokumen,
  melainkan tahap tetap.
- **TIDAK ada stempel/tanda tangan** MD di dokumen cetak. Halaman pengesahan
  tidak berubah sama sekali.
- **Hanya untuk dokumen yang perlu persetujuan PJO** (saat ini: SOP). IK/SP
  yang disetujui SH/DH sendiri TIDAK lewat MD.
- **AI di tahap MD bisa dimatikan Admin.**
- Akun MD **hanya bisa dibuat Admin**.
- Manusia yang memutuskan; AI hanya membantu (adopsi/edit/tolak) — CLAUDE.md §12.

### Manajemen akun MD
Section baru di halaman manajemen akun, khusus akun MD, dengan tombol
**Konfigurasi**. Isi yang diminta pemilik: aktifkan AI, nonaktifkan user.

**Usulan tambahan (menunggu keputusan pemilik):**

1. **Cakupan jenis dokumen** — centang jenis mana yang wajib lewat MD.
   Sekarang SOP saja; kelak IK/SP/JSA bisa menyusul tanpa ubah kode.
2. **Batas waktu tinjau (SLA)** — dokumen yang mengendap di MD lebih dari N hari
   ditandai di dashboard, supaya tak diam-diam macet.
3. **Reset kata sandi** — penting justru karena akunnya BERSAMA: begitu ada
   orang pindah/keluar, sandinya harus bisa diganti cepat.

> Usulan "pengganti saat berhalangan" DIBATALKAN — tidak relevan, sebab akunnya
> memang bersama dan siapa pun di departemen itu bisa masuk.

### Konsekuensi akun bersama yang perlu disadari
Audit log akan mencatat **"MD"**, bukan nama orang yang benar-benar meninjau.
Untuk dokumen mutu bergaya ISO, ketertelusuran "siapa meninjau apa" biasanya
diminta auditor. Ini keputusan pemilik dan bukan penghalang — hanya perlu
disadari sejak awal, sebab menambahkan ketertelusuran belakangan jauh lebih
mahal daripada sekarang.

### Catatan teknis
`HANDOVER-MIGRASI.md` merencanakan pemecahan alur 2-slot
(`reviewer_id`/`approver_id`) jadi tabel `document_stages`. Rencana itu disusun
ketika bentuk MD belum diketahui.

Sekarang bentuknya sudah jelas dan **jauh lebih sederhana**: MD tak dipilih,
posisinya tetap, dan hanya berlaku untuk satu jenis dokumen. Karena itu tabel
tahapan penuh kemungkinan berlebihan — cukup satu status baru + izin
`document.review_md`. Bandingkan kedua pendekatan sebelum memutuskan.

---

## 3. Masukan Non-Staff atas dokumen BERLAKU

Non-Staff **tetap read-only atas ISI dokumen** — tidak mengedit, tidak mengubah
status, tidak menyetujui. Yang bertambah hanya kanal masukan terpisah.
Aturan CLAUDE.md §6 tidak berubah maknanya.

### Dua kanal
- **Aplikasi mobile** — tahan dokumen → "Report". Rangkanya sudah ada di
  `lib/PRODUKSI/report.dart`, tinggal dipasang di layar generik supaya berlaku
  di ketujuh departemen sekaligus.
- **Web** — pada halaman **Dokumen Berlaku** milik Non-Staff. *(Permintaan
  tambahan 1 Agustus 2026.)* Orang lapangan tak selalu pegang HP saat di kantor.

Keduanya menulis ke tabel yang SAMA supaya tak ada dua sumber kebenaran.

### Letak masukan untuk SH — **DIPUTUSKAN: menyatu dengan alur revisi**

```
Lonceng: "3 masukan baru pada SOP HANDOVER"
        ↓
Dokumen Berlaku:  SOP HANDOVER   [3 masukan]   ← lencana
        ↓
Detail dokumen → panel "Masukan Lapangan"
   [x] Langkah 5 tidak sesuai kondisi pit
   [ ] Alat pelindung kurang disebut
        ↓
   [Ajukan Revisi] → yang dicentang otomatis masuk ke alasan revisi
```

Alasan dipilih: masukan jadi **pemicu tindakan**, bukan arsip mati. Kotak-masuk
terpisah membuat SH berpindah-pindah halaman dan mudah terlupakan.

### Tabel `document_feedback` (migration sudah dibuat, belum dijalankan)
`feedback_number` · `document_id` · `user_id` · `isi` ·
`status` (baru/dibaca/diadopsi/ditolak) · `balasan` · `replied_by` ·
`replied_at` · `revision_document_id`

Kolom `balasan` ada supaya orang lapangan tahu masukannya berujung ke mana —
tanpa itu, mereka berhenti mengirim masukan setelah beberapa kali didiamkan.

---

## 4. Form alasan saat Ajukan Revisi

Sekarang: tekan "Ajukan Revisi" → langsung muncul konfirmasi SweetAlert.

Diminta: **isi form dulu** (apa yang akan direvisi), **baru** konfirmasi muncul.

Menyentuh `DocumentRevisionController::requestRevision` dan halaman yang memuat
tombol itu. Alasannya disimpan agar terbaca pembuat saat menyusun draft revisi.

---

## 5. Revisi mengadopsi masukan Non-Staff

Form pada nomor 4 bisa **mencentang masukan** dari nomor 3, dan yang dicentang
otomatis jadi bahan alasan revisi. Masukan yang diadopsi berubah status jadi
`diadopsi` dan tertaut ke dokumen revisinya lewat `revision_document_id`.

Dengan begitu pertanyaan "kenapa dokumen ini direvisi?" bisa dijawab sampai ke
masukan orang lapangan yang memicunya.

---

## Fitur yang menyusul (belum dirinci pemilik)

- **Unggah dokumen / template** untuk menampung jenis di luar SOP/IK/SP/JSA
  (memo, MSDS, instruksi KTT, FK, PX, poster, sertifikat SIO, …). Aplikasi
  mobile sudah disiapkan: cukup tambah satu baris di `lib/katalog.dart`.
- **Notifikasi email** (SMTP Laravel sendiri, menunggu kredensial IT PPA).
