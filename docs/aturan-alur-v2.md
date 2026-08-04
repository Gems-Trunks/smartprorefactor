# Aturan Alur Peninjauan & Persetujuan (v2) — SmartPro

> Sumber: keputusan pemilik produk (chat revisi). Dipakai untuk Fase B (logika
> kandidat dropdown peninjau/penyetuju + validasi). SHE & Plant adalah dept khusus
> untuk JSA.

## Peran (Fase A)
- **Non-Staff** (dulu "staff"): read-only, TIDAK bisa membuat dokumen.
- **Group Leader (GL)**: satu-satunya PEMBUAT. Tidak meninjau.
- **Section Head (SH)** & **Departemen Head (DH)**: meninjau &/atau menyetujui (sesuai matriks).
- **Pimpinan (PJO)**: **PENYETUJU SAJA — TIDAK PERNAH meninjau.** Bisa menyetujui
  SEMUA dokumen. Melihat 7 departemen; menyetujui akun Non-Staff baru.

## Matriks PENINJAU (1 orang, dipilih GL) — PJO tidak pernah masuk
| Jenis | Dept dokumen | Kandidat peninjau |
|---|---|---|
| SOP | mana pun | SH/DH **dept sendiri** |
| IK  | mana pun | SH/DH **dept sendiri** |
| SP  | mana pun | SH/DH **dept sendiri** |
| JSA | **selain** SHE & Plant | **GL** **SHE** & **Plant** (v3 rev) |
| JSA | SHE | **GL Plant** **+** SH/DH **SHE** & **Plant** (v3 rev) |
| JSA | Plant | **GL SHE** **+** SH/DH **SHE** & **Plant** (v3 rev) |

## Matriks PENYETUJU (approver) — PJO selalu boleh
| Jenis | Dept dokumen | Kandidat penyetuju |
|---|---|---|
| **SOP** | mana pun | **PJO saja** |
| IK  | mana pun | PJO **atau** SH/DH dept sendiri |
| SP  | mana pun | PJO **atau** SH/DH dept sendiri |
| JSA | mana pun | PJO **atau** SH/DH **dept PEMBUAT** (v3 rev) |

> **Catatan JSA (v3 rev — menggantikan aturan lama).** Peninjauan dan pengesahan
> JSA sengaja DIPISAH ke pihak berbeda:
> - **Peninjauan diserahkan ke SHE & Plant** karena menilai bahaya & tindakan
>   pengendalian adalah soal kompetensi K3, bukan hierarki. Untuk JSA dari dept
>   lain, peninjaunya **GL SHE & Plant** — praktisi yang paling dekat dengan
>   pekerjaan lapangan.
> - **Pengesahan tetap di dept PEMBUAT** (SH/DH-nya) atau PJO, karena merekalah
>   yang bertanggung jawab atas pekerjaan itu.
> - **Aturannya per-DEPARTEMEN, bukan "SHE+Plant sebagai satu blok".** Seorang GL
>   SHE/Plant boleh meninjau JSA dari departemen mana pun **KECUALI departemennya
>   sendiri** — jadi JSA buatan SHE tetap boleh ditinjau **GL Plant**, dan
>   sebaliknya. Yang dilarang hanyalah menilai pekerjaan timnya sendiri.
> - JSA buatan SHE/Plant sendiri juga selalu punya jalur **SH/DH** SHE & Plant
>   ("harus dari SH"), sehingga tetap bisa ditinjau walau GL dept lain kosong.
> - Pada semua cabang, pembuat **mustahil** masuk daftar peninjaunya sendiri:
>   GL sedepartemen dengan dokumen selalu dibuang, dan pembuat selalu GL.

## Catatan penting
- **PJO = penyetuju saja.** Tidak pernah jadi kandidat peninjau untuk jenis apa pun.
- **SOP**: approver WAJIB PJO (peninjau SH/DH otomatis ≠ approver → tetap terpisah).
- **IK, SP, JSA**: approver BOLEH orang/peran yang SAMA dengan peninjau
  (aturan "peninjau ≠ penyetuju" DILONGGARKAN untuk jenis ini).
- **GL BUKAN peninjau — KECUALI GL SHE & Plant untuk JSA** (v3 rev). Pengecualian
  ini ditegakkan dua lapis: izin terpisah `document.review_jsa` (hanya JSA) +
  pembatasan departemen di `User::canReviewJsa()` (hanya SHE/Plant). GL tidak
  pernah memegang `document.review` penuh, jadi SOP/IK/SP tetap tertutup baginya
  walau URL-nya ditempel langsung.
- JSA selalu bisa dimulai (dibuat) oleh GL dept terkait.
