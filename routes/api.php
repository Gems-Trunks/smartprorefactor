<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DocumentApiController;
use App\Http\Controllers\Api\DocumentFileController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Rute API — dipakai aplikasi mobile (Flutter)
|--------------------------------------------------------------------------
|
| Seluruh berkas ini TAMBAHAN. Tidak ada satu pun rute, controller, atau view
| sisi web yang berubah karenanya — paritas cetak PDF dan 76 test tetap utuh.
|
| Bedanya dengan sisi web: di sini autentikasi memakai TOKEN Sanctum lewat
| header `Authorization: Bearer <token>`, bukan sesi cookie. Aplikasi mobile
| menyimpan tokennya di SharedPreferences.
|
| Laravel otomatis memberi awalan `/api` pada seluruh rute di berkas ini.
*/

// Rem percobaan tebak kata sandi: 6 kali per menit per IP (CLAUDE.md §15).
Route::post('login', [AuthController::class, 'login'])
    ->middleware('throttle:6,1')
    ->name('api.login');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('logout', [AuthController::class, 'logout'])->name('api.logout');
    Route::get('me', [AuthController::class, 'me'])->name('api.me');

    /*
    | Dokumen BERLAKU — satu rute untuk semua jenis & departemen.
    |   /api/documents?type=SOP&department=ICTMD
    | Menambah jenis dokumen baru TIDAK menambah rute di sini (CLAUDE.md §7).
    */
    Route::get('documents', [DocumentApiController::class, 'index'])->name('api.documents.index');
    Route::get('documents/{document}', [DocumentApiController::class, 'show'])->name('api.documents.show');

    // Byte PDF. Bentuk jalurnya menyesuaikan cara mobile menyusun URL berkas:
    // `{publicUrl}/{jenis}/{berkas}` — lihat DocumentFileController.
    Route::get('files/{jenis}/{berkas}', [DocumentFileController::class, 'show'])
        ->name('api.files.show');
});
