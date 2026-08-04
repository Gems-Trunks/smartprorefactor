<?php

use App\Http\Controllers\Api\AttachmentCommentApiController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DocumentApiController;
use App\Http\Controllers\Api\DocumentFileController;
use App\Http\Controllers\Api\FeedbackApiController;
use App\Http\Controllers\Api\ReviewApiController;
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

    /*
    | Masukan lapangan Non-Staff (FITUR-BARU-v4 §3) — padanan "Report" di
    | aplikasi lama, tapi pengirimnya diambil dari token, bukan dari badan
    | permintaan. Menulis ke tabel yang SAMA dengan kanal web.
    */
    Route::get('masukan', [FeedbackApiController::class, 'index'])->name('api.feedback.index');
    // Rem yang sama dengan kanal web — satu orang tak boleh bisa membanjiri
    // lonceng SH/DH dari HP (CLAUDE.md §15).
    Route::post('documents/{document}/masukan', [FeedbackApiController::class, 'store'])
        ->middleware('throttle:10,1')->name('api.feedback.store');

    // Byte PDF. Bentuk jalurnya menyesuaikan cara mobile menyusun URL berkas:
    // `{publicUrl}/{jenis}/{berkas}` — lihat DocumentFileController.
    Route::get('files/{jenis}/{berkas}', [DocumentFileController::class, 'show'])
        ->name('api.files.show');

    /*
    | Peninjauan dokumen dari HP — SH/DH untuk semua jenis, GL SHE & Plant untuk
    | JSA saja. Gate `review-access` yang sama dengan menu web dipakai ulang
    | (AppServiceProvider), jadi daftar siapa-boleh-meninjau cuma ada satu.
    |
    | Wewenang per-dokumen masih diperiksa lagi di dalam controller lewat
    | ReviewAccess: gate ini hanya membuka pintu menunya.
    */
    Route::middleware('can:review-access')->group(function () {
        Route::get('review', [ReviewApiController::class, 'index'])->name('api.review.index');
        Route::get('review/{document}', [ReviewApiController::class, 'show'])->name('api.review.show');
        Route::post('review/{document}', [ReviewApiController::class, 'store'])
            ->middleware('throttle:30,1')->name('api.review.store');

        Route::post('attachments/{attachment}/komentar', [AttachmentCommentApiController::class, 'store'])
            ->middleware('throttle:20,1')->name('api.attachments.comment');
    });
});
