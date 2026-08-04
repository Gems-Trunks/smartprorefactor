<?php

use App\Http\Controllers\ApprovalController;
use App\Http\Controllers\AttachmentCommentController;
use App\Http\Controllers\AuditController;
use App\Http\Controllers\Auth\LoginController;
use App\Http\Controllers\Auth\RegisterController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\DocumentController;
use App\Http\Controllers\DocumentFeedbackController;
use App\Http\Controllers\DocumentPdfController;
use App\Http\Controllers\DocumentRevisionController;
use App\Http\Controllers\DocumentStaffStatusController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\OffDayController;
use App\Http\Controllers\PageController;
use App\Http\Controllers\MdReviewController;
use App\Http\Controllers\ReviewController;
use App\Http\Controllers\UserApprovalController;
use App\Http\Controllers\UserManagementController;
use Illuminate\Support\Facades\Route;

Route::get('/', fn () => redirect()->route(auth()->check() ? 'dashboard' : 'login'));

/*
|--------------------------------------------------------------------------
| Tamu (login / pendaftaran)
|--------------------------------------------------------------------------
*/
Route::middleware('guest')->group(function () {
    Route::get('login', [LoginController::class, 'create'])->name('login');
    Route::post('login', [LoginController::class, 'store'])->name('login.store');
    Route::get('register', [RegisterController::class, 'create'])->name('register');
    Route::post('register', [RegisterController::class, 'store'])->name('register.store');
});

/*
|--------------------------------------------------------------------------
| Terautentikasi
|--------------------------------------------------------------------------
*/
Route::middleware('auth')->group(function () {
    Route::post('logout', [LoginController::class, 'destroy'])->name('logout');

    // Boleh diakses akun yang BELUM aktif (pending/rejected) — halaman tunggu.
    Route::get('pending', [PageController::class, 'pending'])->name('pending');

    // Semua di bawah ini mewajibkan akun aktif.
    Route::middleware('active')->group(function () {
        Route::get('dashboard', [DashboardController::class, 'index'])->name('dashboard');

        // Komentar foto lampiran (PRD v3.1 §6.2)
        Route::post('attachments/{attachment}/comment', [AttachmentCommentController::class, 'store'])->name('attachments.comment');

        // Informasi Akun (semua peran) — lihat & sunting foto, no. HP, email
        Route::get('akun', [PageController::class, 'account'])->name('account.info');
        Route::put('akun', [PageController::class, 'updateAccount'])->name('account.update');

        /*
        | Ketersediaan diri: cuti / off day / dinas luar (FITUR-BARU-v4 §6).
        | Tanpa alur persetujuan — langsung berlaku, dikonfirmasi di layar.
        | Terbuka bagi semua peran: off GL pun berguna sebagai keterangan bagi
        | SH yang hendak mengajukan revisi atas dokumennya.
        */
        Route::post('off', [OffDayController::class, 'store'])->name('off.store');
        Route::delete('off/{off}', [OffDayController::class, 'destroy'])->name('off.destroy');

        // Audit Log (menu tersendiri, PRD v3.1 §9)
        Route::get('audit-log', [AuditController::class, 'index'])
            ->middleware('can:audit.view')->name('audit.index');

        // Notifikasi lonceng
        Route::get('notifications/{id}/open', [NotificationController::class, 'open'])->name('notifications.open');
        Route::post('notifications/read-all', [NotificationController::class, 'readAll'])->name('notifications.readAll');

        /*
        | Dokumen — PEMBUATAN & wizard pengisian.
        | Nama route = nama view = nama method, satu banding satu (CLAUDE.md §3).
        */
        Route::get('documents', [DocumentController::class, 'index'])->name('documents.index');
        Route::middleware('can:document.create')->group(function () {
            Route::get('documents/create', [DocumentController::class, 'create'])->name('documents.create');
            Route::post('documents', [DocumentController::class, 'store'])->name('documents.store');
        });
        Route::get('documents/{document}', [DocumentController::class, 'show'])->name('documents.show');
        Route::get('documents/{document}/edit', [DocumentController::class, 'edit'])->name('documents.edit');
        Route::post('documents/{document}/step', [DocumentController::class, 'saveStep'])->name('documents.saveStep');
        Route::post('documents/{document}/autosave', [DocumentController::class, 'autosave'])->name('documents.autosave');
        Route::post('documents/{document}/lampiran-upload', [DocumentController::class, 'uploadAttachment'])->name('documents.uploadAttachment');
        Route::post('documents/{document}/submit', [DocumentController::class, 'submit'])->name('documents.submit');
        Route::post('documents/{document}/withdraw', [DocumentController::class, 'withdraw'])->name('documents.withdraw');
        Route::delete('documents/{document}', [DocumentController::class, 'destroy'])->name('documents.destroy');

        // Keluaran cetak — PDF & pratinjau layar (satu sumber: schema jenis).
        Route::get('documents/{document}/preview', [DocumentPdfController::class, 'preview'])->name('documents.preview');
        Route::get('documents/{document}/pdf', [DocumentPdfController::class, 'pdf'])->name('documents.pdf');

        // Status Dokumen Staff — pantauan read-only (PRD v3.1 §3.3)
        Route::get('status-dokumen-staff', [DocumentStaffStatusController::class, 'staffStatus'])->name('documents.staffStatus');

        /*
        | Dokumen — DAUR HIDUP pasca-terbit: Berlaku, revisi Tipe B, Tidak Berlaku.
        */
        /*
        | Masukan lapangan Non-Staff atas dokumen Berlaku (FITUR-BARU-v4 §3).
        | Kanal TERPISAH dari isi dokumen — Non-Staff tetap read-only atas
        | dokumennya sendiri. Batas siapa-boleh-apa ditegakkan di controller
        | (gate `beri-masukan` + Document::bisaDiberiMasukanOleh).
        */
        // Rem 10/menit: masukan diketik manusia, jadi sepuluh per menit sudah
        // jauh di atas pemakaian wajar — sementara tanpa rem satu orang bisa
        // membanjiri lonceng SH/DH dari HP (CLAUDE.md §15).
        Route::post('documents/{document}/masukan', [DocumentFeedbackController::class, 'store'])
            ->middleware('throttle:10,1')->name('documents.feedback.store');
        Route::post('masukan/{feedback}/balas', [DocumentFeedbackController::class, 'respond'])->name('documents.feedback.respond');

        Route::get('dokumen-revisi', [DocumentRevisionController::class, 'revisions'])->name('documents.revisions');
        Route::get('dokumen-berlaku', [DocumentRevisionController::class, 'published'])->name('documents.published');
        Route::get('dokumen-tidak-berlaku', [DocumentRevisionController::class, 'obsolete'])->name('documents.obsolete');
        Route::middleware('can:document.request_revision')->group(function () {
            Route::post('documents/{document}/request-revision', [DocumentRevisionController::class, 'requestRevision'])->name('documents.requestRevision');
            Route::post('documents/{document}/cancel-revision-b', [DocumentRevisionController::class, 'cancelRevisionB'])->name('documents.cancelRevisionB');
            Route::post('documents/{document}/make-obsolete', [DocumentRevisionController::class, 'makeObsolete'])->name('documents.makeObsolete');
        });

        /*
        | Peninjauan — 'review-access' (AppServiceProvider) = SH/DH, plus GL
        | SHE/Plant yang meninjau JSA saja. Batas JENIS dokumennya ditegakkan
        | ReviewController::authorizeReviewer(), bukan gate ini.
        */
        Route::middleware('can:review-access')->group(function () {
            Route::get('review', [ReviewController::class, 'index'])->name('review.index');
            Route::get('review/{document}', [ReviewController::class, 'show'])->name('review.show');
            Route::post('review/{document}', [ReviewController::class, 'store'])->name('review.store');
            Route::post('review/{document}/ai', [ReviewController::class, 'aiAnalyze'])->name('review.ai');
            Route::post('review/{document}/cancel-revision', [ReviewController::class, 'cancelRevision'])->name('review.cancelRevision');
        });

        /*
        | Peninjauan Management Development — tahap KEDUA (sistematika penulisan),
        | sesudah SH/DH dan sebelum PJO.
        |
        | Izinnya SENGAJA terpisah dari `review-access`: MD tak boleh masuk
        | antrean peninjauan tahap pertama, dan sebaliknya SH/DH tak boleh
        | mengerjakan tahap MD.
        */
        Route::middleware('can:document.review_md')->group(function () {
            Route::get('review-md', [MdReviewController::class, 'index'])->name('review.md');
            Route::get('review-md/{document}', [MdReviewController::class, 'show'])->name('review.md.show');
            Route::post('review-md/{document}', [MdReviewController::class, 'store'])->name('review.md.store');
            Route::post('review-md/{document}/ai', [MdReviewController::class, 'aiAnalyze'])->name('review.md.ai');
        });

        // Persetujuan
        Route::middleware('can:document.approve')->group(function () {
            Route::get('approvals', [ApprovalController::class, 'index'])->name('approvals.index');
            Route::get('approvals/{document}', [ApprovalController::class, 'show'])->name('approvals.show');
            Route::post('approvals/{document}', [ApprovalController::class, 'store'])->name('approvals.store');
        });

        // Persetujuan pendaftaran akun — Admin IT & PJO lintas 7 departemen.
        Route::middleware('can:user.approve_registration')->group(function () {
            Route::get('users/pending', [UserApprovalController::class, 'index'])->name('users.pending');
            Route::post('users/{user}/approve', [UserApprovalController::class, 'approve'])->name('users.approve');
            Route::post('users/{user}/reject', [UserApprovalController::class, 'reject'])->name('users.reject');
        });

        // Manajemen user (Admin IT)
        Route::middleware('can:user.manage')->group(function () {
            Route::get('users', [UserManagementController::class, 'index'])->name('users.index');
            Route::get('users/create', [UserManagementController::class, 'create'])->name('users.create');
            Route::post('users', [UserManagementController::class, 'store'])->name('users.store');
            Route::post('users/{user}/toggle-status', [UserManagementController::class, 'toggleStatus'])->name('users.toggleStatus');
            // Konfigurasi akun Management Development (saklar AI, aktif/nonaktif,
            // reset sandi). Hanya Admin — sesuai ketetapan pemilik bahwa akun MD
            // dibuat & dikelola Admin saja.
            Route::post('users/{user}/md-config', [UserManagementController::class, 'updateMd'])->name('users.mdConfig');
        });
    });
});
