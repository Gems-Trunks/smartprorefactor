<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Management Development (MD) — peninjau kedua
    |--------------------------------------------------------------------------
    |
    | MD memeriksa SISTEMATIKA PENULISAN (typo, salah tulis, kalimat tak sesuai)
    | sesudah SH/DH memeriksa SUBSTANSI. Ia MENJEMBATANI menuju PJO — bukan
    | menyetujui.
    |
    | Karena perannya menjembatani ke PJO, ia hanya masuk akal bagi jenis
    | dokumen yang persetujuannya memang di PJO. Saat ini: SOP.
    |
    | IK, SP, dan JSA BELUM masuk. Menambahkannya adalah keputusan pimpinan,
    | bukan keputusan teknis — karena itu daftarnya sengaja ditaruh di berkas
    | konfigurasi yang harus disunting sadar, bukan saklar di layar yang bisa
    | tertekan tanpa sengaja. Setelah pimpinan menyetujui, cukup tambahkan kode
    | jenisnya di sini; tak ada kode lain yang perlu diubah.
    |
    | Berlaku untuk SELURUH departemen.
    |
    */

    'md' => [
        'jenis_wajib' => ['SOP'],
    ],

    /*
    |--------------------------------------------------------------------------
    | Ketersediaan peninjau (FITUR-BARU-v4 §6)
    |--------------------------------------------------------------------------
    |
    | `batas_dokumen` — berapa dokumen berjalan (menunggu ditinjau + dalam
    | peninjauan) yang boleh dipegang SATU peninjau. Sudah mencapai batas =
    | tak bisa dipilih lagi.
    |
    | Angkanya sengaja di sini, BUKAN dipatok di kode: departemen yang hanya
    | punya satu Section Head akan tersendat begitu ia memegang 2 dokumen.
    | Bila di lapangan ternyata terlalu ketat, pemilik cukup menaikkan angka
    | ini — tak ada kode, view, maupun test yang perlu disentuh.
    |
    | Isi 0 untuk mematikan pembatasan sama sekali.
    |
    | `hari_pita` — panjang pita ketersediaan (hari ke depan) pada papan
    | pemilihan peninjau dan kartu dashboard.
    |
    */

    'peninjau' => [
        'batas_dokumen' => 2,
        'hari_pita' => 14,
    ],

];
