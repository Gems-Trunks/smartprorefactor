<?php

namespace App\Providers;

use App\Models\User;
use App\Services\Ai\AiReviewerInterface;
use App\Services\Ai\GeminiReviewer;
use App\Services\Ai\NullReviewer;
use App\Services\Ai\OpenRouterReviewer;
use Illuminate\Pagination\Paginator;
use Illuminate\Support\Facades\Blade;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // Penyedia AI di-abstraksi: berganti penyedia cukup mengubah binding ini,
        // bukan memburu pemanggilan di seluruh kode. Bila AI dimatikan atau
        // penyedianya tak dikenal → NullReviewer, sehingga aplikasi tetap jalan
        // dan halaman tinjau menampilkan pesan "AI sedang dinonaktifkan".
        $this->app->bind(AiReviewerInterface::class, function () {
            if (! config('services.ai.enabled')) {
                return new NullReviewer;
            }

            return match (config('services.ai.provider')) {
                'gemini' => new GeminiReviewer(
                    config('services.gemini.key'),
                    config('services.gemini.model'),
                ),
                'openrouter' => new OpenRouterReviewer(
                    config('services.openrouter.key'),
                    config('services.openrouter.model'),
                ),
                default => new NullReviewer,
            };
        });
    }

    public function boot(): void
    {
        // Penomoran halaman memakai markup Bootstrap 5 — menyamai UI (CDN Bootstrap).
        Paginator::useBootstrapFive();

        // @role('group_leader') … @endrole — gula sintaksis untuk Blade.
        Blade::if('role', fn (string $role) => auth()->check() && auth()->user()->hasRole($role));

        // Boleh MEMBUKA area "Tinjau Dokumen"? Peninjau biasa (SH/DH) plus GL
        // SHE/Plant yang meninjau JSA saja. Dipakai penjaga rute & tampilnya menu;
        // batas JENIS dokumennya ditegakkan ReviewController::authorizeReviewer(),
        // bukan gate ini.
        Gate::define('review-access', fn (User $user) => $user->can('document.review') || $user->canReviewJsa());

        // Boleh MEMBERI MASUKAN atas dokumen Berlaku (FITUR-BARU-v4 §3)?
        //
        // HANYA Non-Staff. Peran lain sudah punya kanal resminya sendiri: GL
        // menyusun, SH/DH meninjau & mengajukan revisi, PJO menyetujui —
        // memberi mereka kanal masukan justru memecah jejak keputusan.
        //
        // Sengaja gate berbasis JABATAN, bukan izin spatie baru: aturannya
        // memang soal jabatan, dan menambah izin menuntut seeder dijalankan
        // ulang + cache izin di-reset (HANDOVER-MIGRASI.md §7.0).
        Gate::define('beri-masukan', fn (User $user) => $user->jabatan === User::JABATAN_STAFF);
    }
}
