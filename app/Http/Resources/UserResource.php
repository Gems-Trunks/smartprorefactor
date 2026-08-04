<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Bentuk data user yang dikirim ke aplikasi mobile.
 *
 * Kunci `nama`, `departemen`, dan `role` memakai bahasa Indonesia karena itulah
 * yang sudah dibaca aplikasi mobile (`lib/auth_service.dart`). Model kita
 * memakai `name` dan relasi `department`, jadi pemetaan ulang dilakukan DI SINI
 * — jangan pernah mengirim model mentah, sebab itu ikut membocorkan kolom
 * seperti `password` dan `remember_token`.
 *
 * @mixin \App\Models\User
 */
class UserResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'nrp' => $this->nrp,
            'nama' => $this->name,

            // Kode departemen versi SmartPro (mis. ICTMD, FAW-SCM). Aplikasi
            // mobile lama memakai kosakata sendiri (COE = ICTMD,
            // FALOG = FAW-SCM); penyelarasannya dikerjakan di sisi mobile.
            'departemen' => $this->department?->code,
            'departemen_nama' => $this->department?->name,

            // Jabatan struktural — penentu alur persetujuan (PRD v2 §2.1).
            'role' => $this->jabatan,
            'role_label' => $this->jabatanLabel(),

            'foto' => $this->photoUrl(),

            /*
            | KAPABILITAS — bukan izin mentah, melainkan jawaban atas pertanyaan
            | yang benar-benar ditanyakan aplikasi: "menu apa yang saya pasang?"
            |
            | Tanpa ini aplikasi hanya tahu `jabatan`, dan harus menebak sendiri
            | siapa boleh meninjau — tebakan yang akan basi begitu matriks peran
            | berubah. Server yang menjawab, aplikasi yang menurut.
            |
            | Menambah kunci aman bagi kontrak lama: AuthApiTest memeriksa
            | struktur sebagai SUBSET, bukan persamaan.
            */
            'bisa_tinjau' => $this->can('document.review') || $this->canReviewJsa(),
            'bisa_tinjau_jsa' => $this->canReviewJsa(),
            'bisa_beri_masukan' => $this->jabatan === \App\Models\User::JABATAN_STAFF,
        ];
    }
}
