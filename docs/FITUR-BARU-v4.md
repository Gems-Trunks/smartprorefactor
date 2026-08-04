# Fitur Baru SmartPro v4 — Daftar Permintaan Pemilik

> Dibuat 1 Agustus 2026. **Sumber kebenaran untuk fitur yang belum dikerjakan.**
> Aturan teknis tetap di `CLAUDE.md`, status migrasi di `HANDOVER-MIGRASI.md`,
> integrasi mobile di `docs/PANDUAN-FLUTTER-MOBILE.md`.
>
> Pemilik tak perlu mengingatkan ulang — semuanya tercatat di sini.

## Status

Terakhir diperbarui: 3 Agustus 2026 · **131 test hijau**.

> **Audit celah 3 Agustus 2026 — 8 lubang ditutup.** Test menguji jalur yang
> sudah dibayangkan; audit ulang menemukan yang tidak. Rinciannya di §7.

| # | Fitur | Status |
|---|---|---|
| 1 | Integrasi aplikasi mobile ↔ SmartPro lewat API | **Sebagian** |
| 2 | Role **Management Development** (peninjau kedua) | **SELESAI** |
| 3 | Masukan Non-Staff (mobile **dan web**) | **SELESAI** |
| 4 | Form alasan saat Ajukan Revisi | **SELESAI** |
| 5 | Revisi SH bisa mengadopsi masukan Non-Staff | **SELESAI** |
| 6 | Ketersediaan reviewer (cuti/off) + co-author terima revisi | **SELESAI** |

**Nomor 1 — yang sudah jalan:** login token Sanctum, daftar dokumen, unduh PDF
(identik dengan versi web), aplikasi mobile dirampingkan 121 → 35 berkas,
COE→ICT MD & FALOG→FAW-SCM, **pengiriman masukan dari HP (nomor 3)**.
**Yang belum:** layar `lib/INFORMASI/` (memo, MSDS, KTT, dll) menunggu fitur
unggah.

**Nomor 2 — yang sudah jalan:** peran + izin `document.review_md`, alur
`verifikasi_md` antara SH/DH dan PJO, halaman tinjau yang SAMA dengan SH/DH,
panel AI yang bisa dimatikan Admin (hilang di layar dan ditolak 403 di server),
prompt AI khusus penulisan (teks anomali = critical, terbukti pada uji nyata),
section akun MD + tombol Konfigurasi (saklar AI, aktif/nonaktif, reset sandi).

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

### Tabel `document_feedback` (migration sudah dijalankan)
`feedback_number` · `document_id` · `user_id` · `isi` ·
`status` (baru/dibaca/diadopsi/ditolak) · `balasan` · `replied_by` ·
`replied_at` · `revision_document_id`

Kolom `balasan` ada supaya orang lapangan tahu masukannya berujung ke mana —
tanpa itu, mereka berhenti mengirim masukan setelah beberapa kali didiamkan.

### Bentuk akhir yang dibangun (3 Agustus 2026)

**Nol migration baru** — tabelnya sudah ada, dan alasan revisi (§4) menumpang
pola yang SUDAH dipakai penolakan approver: `Review` berkeputusan
`needs_revision` dengan awalan `[Pengaju Revisi]`, sehingga otomatis tampil
sebagai "Rangkuman Peninjau" di form revisi pembuat tanpa kolom maupun view baru.

| Berkas | Isi |
|---|---|
| `app/Models/DocumentFeedback.php` | model + `scopeBelumDitindak()` (baru **dan** dibaca) |
| `app/Services/DocumentFeedbackService.php` | penomoran `MSK-2026-0001`, notifikasi SH/DH, `adopsi()`, `alasanRevisi()` |
| `app/Http/Controllers/DocumentFeedbackController.php` | kirim (web) + balas & tutup |
| `app/Http/Controllers/Api/FeedbackApiController.php` | kirim & riwayat (mobile) |
| `app/Http/Resources/FeedbackResource.php` | bentuk JSON untuk mobile |
| `documents/_modal-masukan`, `_modal-revisi`, `_masukan-list` | 3 partial Blade |

**Siapa boleh apa** — gate `beri-masukan` (jabatan Non-Staff) + 
`Document::bisaDiberiMasukanOleh()` (departemen sama, dokumen Berlaku).
Sengaja gate berbasis jabatan, BUKAN izin spatie baru: menambah izin menuntut
seeder dijalankan ulang + `permission:cache-reset`, jebakan yang sudah pernah
memakan waktu (HANDOVER-MIGRASI.md §7.0).

**Alur yang terpasang**

```
Non-Staff (HP: tahan dokumen → Beri Masukan | Web: Dokumen Berlaku → Beri Masukan)
        ↓  satu tabel, dua pintu masuk
Lonceng SH/DH departemen itu: "Masukan baru MSK-2026-0001 pada …"
        ↓
Dokumen Berlaku:  SOP …   [3 masukan]   ← lencana (baru + dibaca)
        ↓
Detail dokumen → panel "Masukan Lapangan"  → Balas & Tutup  (status: ditolak)
        ↓                                     ↘ pengirim dinotifikasi
   [Ajukan Revisi] → modal: alasan + centang masukan
        ↓
   masukan → status `diadopsi`, `revision_document_id` terisi, pengirim dinotifikasi
   alasan  → terbaca pembuat di "Dokumen Revisi" & form revisi
```

**Ceilings yang disadari** (bukan bug, keputusan):
- Notifikasi **satu per masukan**, bukan diringkas "3 masukan baru". Ringkasan
  butuh peringkasan/penggabungan lonceng — tambahkan bila loncengnya ramai.
- Nomor `MSK` dihitung dari nomor terbesar tahun berjalan; dua pengiriman pada
  detik yang sama bisa bertabrakan. Aplikasi internal seukuran ini tak pernah
  mengalaminya; bungkus `lockForUpdate` bila kelak perlu.
- Non-Staff hanya melihat masukannya SENDIRI, bukan masukan rekan sedepartemen.

---

## 4. Form alasan saat Ajukan Revisi

Dulu: tekan "Ajukan Revisi" → langsung muncul konfirmasi SweetAlert.

Sekarang: **isi form dulu** (apa yang akan direvisi), **baru** konfirmasi muncul.

Terpasang di `documents/_modal-revisi.blade.php`, dipakai BERSAMA oleh halaman
Dokumen Berlaku dan halaman detail dokumen — satu form, bukan dua yang harus
disamakan. `requestRevision` menolak pengajuan tanpa alasan
(`required_without:masukan` — masukan yang dicentang sudah menjelaskan
sendiri kenapa dokumennya direvisi).

Alasannya terbaca pembuat di DUA tempat: kolom "Feedback Peninjau" pada menu
**Dokumen Revisi**, dan blok "Rangkuman Peninjau" di **form revisi**.

> Modal dibuka kembali otomatis bila validasi gagal (isian dipulihkan `old()`).
> Tanpa itu halaman dimuat ulang dengan modal tertutup dan pesan kesalahannya
> tak pernah terbaca.

---

## 5. Revisi mengadopsi masukan Non-Staff

Form pada nomor 4 bisa **mencentang masukan** dari nomor 3, dan yang dicentang
otomatis jadi bahan alasan revisi. Masukan yang diadopsi berubah status jadi
`diadopsi` dan tertaut ke dokumen revisinya lewat `revision_document_id`.

Dengan begitu pertanyaan "kenapa dokumen ini direvisi?" bisa dijawab sampai ke
masukan orang lapangan yang memicunya.

---

---

## 6. Ketersediaan reviewer: cuti, off day, libur nasional

*(Diusulkan 1 Agustus 2026. **SELESAI 3 Agustus 2026.**)*

### Yang diminta
- Reviewer bisa **mengajukan cuti**, punya **off day**, dan mengenal **libur
  nasional**.
- Terintegrasi ke **pemilihan reviewer oleh GL**: reviewer yang sedang off
  tampil berstatus `(off)`.
- **Batas 2 dokumen per reviewer.** Sudah pegang 2 → tidak bisa diklik
  (*unavailable*).
- Bisa **dimatikan manual**.

### Kenapa dua peran, alasannya berbeda
- **SH/DH** — supaya tidak diberi dokumen untuk ditinjau saat sedang libur.
  Tujuannya *mencegah* penugasan.
- **GL** — supaya pemberi revisi tahu bahwa penyusunnya sedang libur. Tujuannya
  *memberi informasi*, bukan mencegah.

Perbedaan tujuan ini penting: pada SH statusnya **menghalangi pemilihan**, pada
GL statusnya **hanya keterangan**.

### Tambahan: pembuat lebih dari satu — SELESAI
Bila sebuah dokumen punya **pembuat tambahan** (co-author, CLAUDE.md §6), maka
saat dokumen itu direvisi:
- pembuat kedua **ikut terbawa** ke draft revisinya (`DocumentService::requestRevision`)
  dan **dinotifikasi**;
- dokumen itu **muncul juga di menu "Dokumen Saya"** miliknya
  (`DocumentController::index` kini juga mencocokkan `authors`, bukan hanya
  `created_by`).

Celah nyata yang ditutup: co-author tercatat di halaman pengesahan tapi tak
pernah menerima apa pun, dan namanya lenyap dari halaman pengesahan versi baru
karena tak ikut disalin.

### Pertanyaan UI/UX — SUDAH DIJAWAB (3 Agustus 2026)

Dropdown **diganti PAPAN KETERSEDIAAN**: seluruh kandidat berbaris di bawah
SATU header tanggal, sehingga hari yang sama sejajar antar-orang. GL bisa
memindai satu kolom ke bawah — "Kamis semua sudah masuk" — tanpa membaca satu
kalimat pun. Yang penuh/off tetap TAMPIL (menyembunyikan membuat GL bingung
kenapa nama yang ia cari lenyap), diredupkan, dengan alasannya tertulis.

```
Ditinjau Oleh *                                        Agustus 2026
                            Sen Sel Rab Kam Jum Sab Min …
                             3   4   5   6   7   8   9
┌──────────────────────────────────────────────────────────┐
│ ◉ Budi Santoso         ██  ██  ██  ██  ██  ▒▒  ▒▒        │
│   Section Head · ICTMD    Beban ●○ · Tersedia hari ini    │
├──────────────────────────────────────────────────────────┤
│ ○ Rina Wijaya          ░░  ░░  ░░  ▓▓  ██  ▒▒  ▒▒        │
│   Departemen Head · ICTMD Beban ○○ · Cuti — kembali Jum, 7 Agt │
├──────────────────────────────────────────────────────────┤
│ ⊘ Agus Priyono         ██  ██  ██  ██  ██  ▒▒  ▒▒        │  ← diredupkan
│   Section Head · ICTMD    Beban ●● · Penuh — 2 dokumen    │
└──────────────────────────────────────────────────────────┘
  ██ tersedia   ░░ cuti/off   ▒▒ kantor tutup (akhir pekan + libur nasional)
```

**Keputusan desain yang diambil & alasannya**

| Keputusan | Alasan |
|---|---|
| Pita cuma **3 warna** | Akhir pekan & libur nasional digabung jadi "kantor tutup" — keduanya bukan "orang ini absen". Warna keempat jadi hiasan, bukan informasi. |
| Beban sebagai **dua titik** `●○` | Terbaca sekilas sebagai "masih ada ruang"; angka "1/2" menuntut pembacanya berhitung. |
| **Nol JavaScript** | Kendalinya `<input type="radio">` sungguhan di dalam `<label>` selebar baris → klik sebaris, panah keyboard, fokus terlihat, `disabled` ditegakkan peramban. |
| Batas 2 dokumen **tak berlaku bagi penyetuju** | PJO hanya satu orang; memblokirnya berarti seluruh SOP di 7 departemen berhenti bisa dikirim. Di sana ketersediaan hanya keterangan. |
| Off **langsung berlaku** | Ini sinyal penjadwalan, bukan cuti kepegawaian (itu tetap urusan HCGA). Penjaganya konfirmasi SweetAlert, bukan antrean persetujuan baru. |
| Off **tak menarik** dokumen berjalan | Memindahkan dokumen diam-diam merusak ketertelusuran. Pembuatnya cukup diberi tahu lewat lonceng. |
| Batas ditaruh di **config** | Departemen dengan satu SH tersendat begitu ia memegang 2 dokumen; `smartpro.peninjau.batas_dokumen` adalah jalan keluarnya tanpa ubah kode (0 = tanpa batas). |

**Kartu "Ketersediaan Saya"** di dashboard (GL/SH/DH/PJO): pil status, meteran
beban, pita 14 hari yang SAMA persis dengan yang dilihat GL tentang dirinya,
daftar off yang tercatat, dan tombol **Ajukan Off** → modal (jenis · mulai ·
sampai · catatan) → konfirmasi → tersimpan.

**Keadaan buntu** (semua kandidat penuh/off) ditangani terang-terangan: papan
tetap ditampilkan supaya GL melihat SEBABNYA, disusul "Simpan sebagai draft
dulu — Budi Santoso bisa menerima dokumen lagi pada Kamis, 6 Agustus". Grup
radio yang seluruh anggotanya terkunci sengaja dilewati validator sisi klien,
sehingga tombol **Simpan** benar-benar bisa ditekan.

**Libur nasional** diambil dari `api-harilibur.vercel.app`, di-cache sehari,
gagal = larik kosong. Tanpa paket baru, tanpa tabel, tanpa halaman admin. Bila
API mati, pita hanya kehilangan penanda tanggal merah — akhir pekan tetap
dihitung lokal dan tak ada keputusan alur yang terpengaruh.

**Berkas** — baru: `UserOffDay`, `ReviewerAvailability`, `OffDayController`,
`documents/fields/_papan-ketersediaan`, `partials/_ketersediaan`,
`partials/_pita-style`, migration `user_off_days`, `ReviewerAvailabilityTest`
(12 test). Disunting: `DocumentController` (edit/saveStep/index),
`DashboardController`, `DocumentService`, `DocumentRevisionController`,
`_user_picker`, `dashboard`, `_modal-revisi`, `layouts/app` (validator radio),
`routes/web`, `config/smartpro`.

**Penegakan sisi server** ada di `DocumentController::saringPeninjauTakTersedia()`,
dan sengaja hanya saat pilihannya **BERUBAH** — peninjau yang mengajukan off
SESUDAH ditunjuk tetap memegang dokumennya, jadi memeriksa ulang di tiap
penyimpanan hanya membuat dokumen sah mendadak gagal disimpan.

---

## 7. Audit celah — 8 lubang yang ditutup (3 Agustus 2026)

Semua fitur v4 sudah bertest dan hijau, tapi test hanya menguji jalur yang
sudah dibayangkan penulisnya. Audit ulang menemukan yang tidak. Tiap butir kini
punya testnya sendiri.

| # | Celah | Perbaikan |
|---|---|---|
| A1 | **Bocor otorisasi.** `respond()` hanya memeriksa izin `document.request_revision` — dipegang SEMUA SH/DH — sehingga SH departemen A bisa membalas *dan menutup* masukan dokumen departemen B. | Batas departemen, kecuali pemegang `document.view_all` (PJO/Admin memang lintas 7 dept). |
| A2 | **Batas 2 dokumen bisa dilewati.** Beban dihitung dari status terkirim, padahal `reviewer_id` sudah ditulis sejak draft: menunjuk satu SH di 3 draft sekaligus lolos (bebannya masih 0), lalu ketiganya dikirim. | Batas diperiksa LAGI saat `submit` — saat dokumen benar-benar masuk antrean. Hanya batasnya, bukan status off. |
| A3 | `respond()` bisa **menimpa masukan yang sudah `diadopsi`** lewat POST langsung, merusak jejak "masukan ini memicu revisi mana". | Hanya `baru`/`dibaca` yang bisa dibalas. |
| A4 | **Masukan yang belum dijawab lenyap** saat revisi disahkan: ia menempel di versi lama yang jadi `obsolete`, dan tak muncul di versi baru. | Masukan yang belum ditindak ikut PINDAH ke versi baru saat pengesahan (`ApprovalController`). |
| A5 | Kartu dashboard menampilkan **"Beban tinjau" untuk PJO** yang tak pernah meninjau — bug yang sama sudah diperbaiki di papan penyetuju tapi terlewat di kartu. | Meteran hanya untuk pemegang `document.review`/`canReviewJsa()`. |
| A6 | **Penanda "baru" habis dibaca orang yang bukan penindaknya**: PJO/Admin yang sekadar melihat dokumen dept lain menandainya `dibaca`, SH kehilangan sorotan. | Hanya orang sedepartemen yang menandai. |
| A7 | **Tak ada rem** pengiriman masukan — satu orang bisa membanjiri lonceng SH/DH dari HP. | `throttle:10,1` di rute web & API. |
| A8 | Departemen **tanpa SH/DH aktif** → masukan tersimpan tapi tak seorang pun diberi tahu. | Jatuh ke pemegang `document.view_all` bila daftar kepalanya kosong. |

**Sengaja TIDAK diperbaiki** (disadari, bukan celah): tabrakan nomor `MSK` pada
detik yang sama, dan libur nasional di luar jendela 14 hari saat menghitung hari
kembali. Keduanya bertanda `ponytail:`/komentar dan tak terjadi pada skala PT PPA.

### Jebakan yang ikut ketahuan saat mengerjakannya

`$oldVersion` di `ApprovalController` adalah **query, bukan model** (dipakai
`->exists()` dan `->update()`). Dua akibatnya: `->id` fatal, dan id versi lama
WAJIB dikumpulkan **sebelum** `update(['status' => 'obsolete'])` — sesudahnya
query yang sama menyaring `sedang_direvisi` dan mengembalikan daftar kosong.

---

## 8. Desain ulang tampilan ketersediaan (3 Agustus 2026)

Penilaian pemilik atas versi pertama: nama hari terlalu sempit sehingga
kalender dempet, dan banyak ruang mubazir di kartu dashboard maupun papan
peninjau.

**Akar masalahnya satu:** sel pita dipatok lebar `1,15rem` (18px). Nama hari
8,8px HURUF BESAR terjepit di kotak 18px, sementara sisa lebar kartu dibiarkan
kosong. Perbaikannya bukan menambal ukuran satu per satu melainkan **membuat sel
ELASTIS** (`flex: 1 1 0` / `1fr`) — ruang mubazir hilang dan nama hari lapang
dengan sendirinya, sekali ubah.

**Kartu dashboard → kalender mini, dua kolom.** Grid `repeat(7, 1fr)` mengisi
penuh kolomnya; dua baris = 14 hari dengan tanggal sungguhan. Nama harinya
diambil dari tanggal NYATA baris pertama (pita selalu mulai hari ini, jadi kolom
pertama belum tentu Senin). Kolom kanan memakai ruang yang tadinya kosong:
status, meteran beban, dan daftar off. **Klik tanggal → modal Ajukan Off terbuka
dengan tanggal itu terisi** (mulai & sampai disamakan — off sehari adalah kasus
paling sering).

**Papan peninjau → pita elastis.** Kolom nama dibatasi `minmax(0, 14rem)`, pita
mengambil sisa lebar. Batang naik 0,5rem → 0,9rem, membulat, di atas alur latar
supaya terbaca sebagai satu garis waktu. **Nama hari dihapus dari papan** —
empat belas label mungil itulah yang membuatnya dempet; digantikan celah pemisah
antar-minggu + penanda "3 Agt"/"10 Agt".

**Warna.** Sel off memakai gradasi tema `linear-gradient(310deg, --su-warn1,
--su-warn2)` — sama persis dengan kartu `bg-su-yellow` di dashboard, bukan
`bg-warning` datar yang menyilaukan di batang setipis itu. Arsiran 45° untuk
"kantor tutup" DIBUANG (terbaca seperti noda); ia cukup tanpa-isi.

**Interaktif.** Tiap sel membawa `title` siap-pakai dari
`ReviewerAvailability::pita()` ("Rabu, 5 Agustus — Cuti") — nol JavaScript;
sel kalender terangkat saat hover; klik tanggal membuka modal.

---

## Fitur yang menyusul (belum dirinci pemilik)

- **Unggah dokumen / template** untuk menampung jenis di luar SOP/IK/SP/JSA
  (memo, MSDS, instruksi KTT, FK, PX, poster, sertifikat SIO, …). Aplikasi
  mobile sudah disiapkan: cukup tambah satu baris di `lib/katalog.dart`.
- **Notifikasi email** (SMTP Laravel sendiri, menunggu kredensial IT PPA).
