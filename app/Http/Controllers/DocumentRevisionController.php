<?php

namespace App\Http\Controllers;

use App\Models\Department;
use App\Models\Document;
use App\Models\DocumentFeedback;
use App\Services\DocumentFeedbackService;
use App\Services\DocumentService;
use App\Services\ReviewerAvailability;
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
            // Lencana "[N masukan]" + isi modal Ajukan Revisi (FITUR-BARU-v4 §3).
            // SH/DH melihat SELURUH masukan yang belum ditindak; Non-Staff hanya
            // masukan MILIKNYA SENDIRI — ia tak berkepentingan atas masukan orang lain.
            ->withCount(['feedback as masukan_count' => fn ($q) => $q->belumDitindak()])
            ->with(['feedback' => fn ($q) => $q->with('user', 'replier')->latest()
                ->when($user->can('document.request_revision'),
                    fn ($f) => $f->belumDitindak(),
                    fn ($f) => $f->where('user_id', $user->id))])
            ->when($request->filled('type'), fn ($q) => $q->whereHas('type', fn ($t) => $t->where('code', strtoupper($request->type))))
            ->when($request->filled('q'), fn ($q) => $q->where(fn ($w) => $w->where('doc_number', 'like', "%{$request->q}%")->orWhere('title', 'like', "%{$request->q}%")))
            ->when($canAll && $request->filled('department_id'), fn ($q) => $q->where('department_id', $request->department_id))
            ->latest('published_at');

        if (! $canAll) {
            $query->where('department_id', $user->department_id);
        }

        $documents = $query->paginate(15)->withQueryString();

        return view('documents.published', [
            'documents' => $documents,
            'filterType' => $request->type,
            'filters' => $request->only('q', 'type', 'department_id'),
            'departments' => $canAll ? Department::orderBy('code')->get() : collect(),
            // Jadwal PEMBUAT tiap dokumen — keterangan saja di modal Ajukan
            // Revisi (FITUR-BARU-v4 §6): pada GL ketersediaan tak pernah
            // menghalangi, hanya memberi tahu. Dihitung sekali untuk seluruh
            // halaman, bukan per baris.
            'ketersediaanPembuat' => app(ReviewerAvailability::class)
                ->untuk($documents->pluck('creator')->filter()->unique('id')->values()),
        ]);
    }

    /**
     * Ajukan Revisi (Tipe B) — buat versi baru dari dokumen Berlaku.
     *
     * FITUR-BARU-v4 §4: pengaju WAJIB menuliskan alasannya lebih dulu (dulu
     * langsung jadi begitu tombol ditekan), supaya pembuat tahu apa yang harus
     * diperbaiki. §5: alasan itu boleh berupa masukan lapangan Non-Staff yang
     * dicentang — masukan jadi PEMICU tindakan, bukan arsip mati.
     */
    public function requestRevision(Request $request, Document $document, DocumentFeedbackService $feedbackService): RedirectResponse
    {
        abort_unless($request->user()->can('document.request_revision'), 403);
        abort_unless($document->status === 'published', 422, 'Hanya dokumen Berlaku yang dapat direvisi.');

        // Alasan boleh kosong HANYA bila ada masukan yang dicentang — masukan
        // itu sendiri sudah menjelaskan kenapa dokumennya direvisi.
        $data = $request->validate([
            'alasan' => ['nullable', 'string', 'max:2000', 'required_without:masukan'],
            'masukan' => ['nullable', 'array'],
            'masukan.*' => ['integer'],
        ], [
            'alasan.required_without' => 'Tuliskan alasan revisi, atau centang minimal satu masukan lapangan.',
        ], ['alasan' => 'alasan revisi']);

        // Disaring ke dokumen ini + yang belum ditindak, supaya id sembarang
        // dari luar tak bisa mengadopsi masukan milik dokumen lain.
        $masukan = DocumentFeedback::where('document_id', $document->id)
            ->whereIn('id', $data['masukan'] ?? [])
            ->belumDitindak()->get();

        $new = $this->documents->requestRevision($document, $request->user());

        // Alasan disimpan sebagai Review `needs_revision` — pola yang SAMA
        // dengan penolakan approver, sehingga otomatis tampil sebagai
        // "Rangkuman Peninjau" di form revisi pembuat tanpa view baru.
        $new->reviews()->create([
            'reviewer_id' => $request->user()->id,
            'revision_round' => 0,
            'decision' => 'needs_revision',
            'summary' => '[Pengaju Revisi] '.$feedbackService->alasanRevisi($data['alasan'] ?? null, $masukan),
        ]);

        $feedbackService->adopsi($masukan, $new, $request->user());

        // Pengaju (SH/DH/PJO) TIDAK dibawa ke form edit — draft revisi milik
        // PEMBUAT (GL): muncul kembali di "Status Dokumen"-nya, dinotifikasi,
        // lalu alur review→approve diulang dari awal.
        $new->creator?->notify(new \App\Notifications\DocumentNotification(
            $new, "Dokumen {$new->doc_number} diajukan revisi (Edisi {$new->edisi} Rev {$new->no_revisi}) — silakan perbarui lalu kirim ulang.", 'bi-arrow-repeat', 'documents.index'
        ));

        // Pembuat tambahan ikut diberi tahu (FITUR-BARU-v4 §6). Dokumen yang ikut
        // mereka susun kini muncul juga di "Dokumen Saya" milik mereka — sebelumnya
        // namanya tercantum di halaman pengesahan tapi tak pernah menerima apa pun.
        foreach ($new->authors()->where('is_primary', false)->with('user')->get() as $author) {
            $author->user?->notify(new \App\Notifications\DocumentNotification(
                $new, "Dokumen {$new->doc_number} yang ikut Anda susun diajukan revisi (Edisi {$new->edisi} Rev {$new->no_revisi}).", 'bi-people', 'documents.index'
            ));
        }

        $catatanMasukan = $masukan->isEmpty() ? '' : " {$masukan->count()} masukan lapangan diadopsi.";

        return back()->with('status', "Revisi {$new->displayNumber()} (Edisi {$new->edisi} Rev {$new->no_revisi}) dibuat & dikembalikan ke pembuat ({$new->creator->name}). Versi lama tetap Berlaku sampai revisi disahkan.{$catatanMasukan}");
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
