<?php

namespace App\Http\Controllers;

use App\Models\Department;
use App\Models\Document;
use App\Notifications\DocumentNotification;
use App\Services\AuditService;
use App\Services\DocumentService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * Daur hidup dokumen SESUDAH terbit: daftar Berlaku, pengajuan & pembatalan
 * revisi Tipe B, daftar Dokumen Revisi milik pembuat, serta penonaktifan
 * (Tidak Berlaku).
 *
 * Dipisahkan dari DocumentController yang mengurus PEMBUATAN — dua urusan yang
 * berbeda: yang satu menyusun draft, yang satu mengelola dokumen yang sudah sah.
 */
class DocumentRevisionController extends Controller
{
    public function __construct(private readonly DocumentService $documents) {}

    /** "Dokumen Berlaku" — dokumen published/sedang_direvisi (untuk Ajukan Revisi Tipe B). */
    public function published(Request $request)
    {
        $user = $request->user();

        // v2 2g: SH/GL/DH lihat dokumen Berlaku dept sendiri; PJO/Admin lihat 7 dept.
        $canAll = $user->can('document.view_all');

        $query = Document::with('type', 'department', 'creator')
            ->berlaku()
            ->when($request->filled('type'), fn ($q) => $q->whereHas('type', fn ($t) => $t->where('code', strtoupper($request->type))))
            ->when($request->filled('q'), fn ($q) => $q->where(fn ($w) => $w->where('doc_number', 'like', "%{$request->q}%")->orWhere('title', 'like', "%{$request->q}%")))
            ->when($canAll && $request->filled('department_id'), fn ($q) => $q->where('department_id', $request->department_id))
            ->latest('published_at');

        if (! $canAll) {
            $query->where('department_id', $user->department_id);
        }

        return view('documents.published', [
            'documents' => $query->paginate(15)->withQueryString(),
            'filterType' => $request->type,
            'filters' => $request->only('q', 'type', 'department_id'),
            'departments' => $canAll ? Department::orderBy('code')->get() : collect(),
        ]);
    }

    /** Ajukan Revisi (Tipe B) — buat versi baru dari dokumen Berlaku. */
    public function requestRevision(Request $request, Document $document): RedirectResponse
    {
        abort_unless($request->user()->can('document.request_revision'), 403);
        abort_unless($document->status === 'published', 422, 'Hanya dokumen Berlaku yang dapat direvisi.');

        $new = $this->documents->requestRevision($document, $request->user());

        // Pengaju (SH/DH/PJO) TIDAK dibawa ke form edit — draft revisi milik
        // PEMBUAT (GL): muncul kembali di "Status Dokumen"-nya, dinotifikasi,
        // lalu alur review→approve diulang dari awal.
        $new->creator?->notify(new \App\Notifications\DocumentNotification(
            $new, "Dokumen {$new->doc_number} diajukan revisi (Edisi {$new->edisi} Rev {$new->no_revisi}) — silakan perbarui lalu kirim ulang.", 'bi-arrow-repeat', 'documents.index'
        ));

        return back()->with('status', "Revisi {$new->displayNumber()} (Edisi {$new->edisi} Rev {$new->no_revisi}) dibuat & dikembalikan ke pembuat ({$new->creator->name}). Versi lama tetap Berlaku sampai revisi disahkan.");
    }

    /**
     * Batalkan Revisi Tipe B (v3.1 §4.3): dokumen "Sedang Direvisi" batal
     * diperbarui → versi lama kembali Berlaku, versi baru (belum terbit) dibuang.
     */
    public function cancelRevisionB(Request $request, Document $document): RedirectResponse
    {
        abort_unless($request->user()->can('document.request_revision'), 403);
        abort_unless($document->status === 'sedang_direvisi', 422, 'Hanya dokumen yang sedang direvisi yang dapat dibatalkan.');

        \Illuminate\Support\Facades\DB::transaction(function () use ($document) {
            // Versi baru = dokumen bernomor sama yang belum terbit. JANGAN cari via
            // no_revisi + 1 — roll-over edisi membuat revisi berikutnya bernomor 0.
            $new = Document::where('doc_number', $document->doc_number)
                ->where('id', '!=', $document->id)
                ->whereIn('status', ['draft', 'waiting_for_review', 'in_review', 'rejected'])
                ->latest('id')->first();

            $document->update(['status' => 'published']);   // versi lama kembali Berlaku
            $new?->delete();                                 // buang versi baru (belum terbit)
        });

        app(\App\Services\AuditService::class)->log('document.cancel_revision_b', $document->id);

        return back()->with('status', "Revisi {$document->displayNumber()} dibatalkan; versi lama kembali Berlaku.");
    }

    /**
     * "Dokumen Revisi" — dokumen yang perlu DIREVISI pembuat:
     * (a) Tipe A: ditolak peninjau/approver; (b) Tipe B: draft revisi dari
     * pengajuan revisi SH/DH/PJO atas dokumen Berlaku (revises_document_id).
     */
    public function revisions(Request $request)
    {
        $user = $request->user();

        // Hanya PEMBUAT yang melihat dokumennya di sini. Peninjau memantau lewat
        // Tinjau Dokumen → Status Revisi (v3.1 §0/§4.2), bukan menu ini.
        $documents = Document::with('type', 'department', 'reviews.annotations')
            ->where(function ($q) {
                $q->where('status', 'rejected')
                    ->orWhere(fn ($w) => $w->whereNotNull('revises_document_id')->where('status', 'draft'));
            })
            ->when(! $user->can('document.view_all'), fn ($q) => $q->where('created_by', $user->id))
            ->latest('updated_at')
            ->paginate(15);

        return view('documents.revisions', ['documents' => $documents]);
    }

    /** Jadikan Tidak Berlaku (obsolete) — dokumen Berlaku dinonaktifkan (v2 Fase D). */
    public function makeObsolete(Request $request, Document $document): RedirectResponse
    {
        abort_unless($request->user()->can('document.request_revision'), 403);
        abort_unless($document->status === 'published', 422, 'Hanya dokumen Berlaku yang dapat dinonaktifkan.');

        $document->update(['status' => 'obsolete']);
        app(\App\Services\AuditService::class)->log('document.make_obsolete', $document->id, ['from' => 'published']);

        return back()->with('status', "Dokumen {$document->displayNumber()} kini Tidak Berlaku.");
    }

    /** "Dokumen Tidak Berlaku" (obsolete) — daftar + opsi hapus (v2 Fase D).
     *  GL boleh MELIHAT (read-only, dept sendiri); hapus tetap SH/DH/PJO/Admin. */
    public function obsolete(Request $request)
    {
        $user = $request->user();
        abort_unless($user->can('document.request_revision') || $user->can('document.view_all') || $user->can('document.create'), 403);
        $canAll = $user->can('document.view_all');

        $query = Document::with('type', 'department', 'creator')
            ->where('status', 'obsolete')
            ->when(! $canAll, fn ($q) => $q->where('department_id', $user->department_id))
            ->when($canAll && $request->filled('department_id'), fn ($q) => $q->where('department_id', $request->department_id))
            ->when($request->filled('q'), fn ($q) => $q->where(fn ($w) => $w->where('doc_number', 'like', "%{$request->q}%")->orWhere('title', 'like', "%{$request->q}%")))
            ->latest('updated_at');

        return view('documents.obsolete', [
            'documents' => $query->paginate(15)->withQueryString(),
            'filters' => $request->only('q', 'department_id'),
            'departments' => $canAll ? Department::orderBy('code')->get() : collect(),
        ]);
    }

}
