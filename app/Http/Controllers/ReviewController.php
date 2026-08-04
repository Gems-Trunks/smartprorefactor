<?php

namespace App\Http\Controllers;

use App\Models\Document;
use App\Services\Ai\AiReviewerInterface;
use App\Services\AuditService;
use App\Services\ReviewAccess;
use App\Services\ReviewDecision;
use App\Services\SchemaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/**
 * Peninjauan dokumen (PRD v2 §3). Peninjau = document.reviewer_id (ditentukan
 * saat pembuat mengisi, sesuai jabatan pembuat). Per-item annotations; lolos ->
 * pending_approval, ada temuan -> rejected (kembali ke pembuat).
 */
class ReviewController extends Controller
{
    public function __construct(
        private readonly AuditService $audit,
        private readonly ReviewAccess $akses,
    ) {}

    /** Antrian "Tinjau Dokumen" + bagian "Status Revisi" (dokumen yang saya tolak). */
    public function index(Request $request)
    {
        $user = $request->user();

        // Perlu ditinjau: menunggu (belum disentuh) + sedang ditinjau.
        $documents = $this->akses->antrian($user, ['waiting_for_review', 'in_review'])
            ->latest('submitted_at')->paginate(15);

        // Status Revisi: dokumen yang saya tolak — dipantau (bisa Batalkan Revisi) (v3.1 §4.3).
        $statusRevisi = $this->akses->antrian($user, ['rejected'])
            ->latest('updated_at')->get();

        return view('review.index', compact('documents', 'statusRevisi'));
    }

    /** Halaman tinjauan per-item. Membuka dokumen menandai in_review (v3.1 §4.2). */
    public function show(Request $request, Document $document, ReviewDecision $keputusan)
    {
        $this->authorizeReviewer($request, $document, ['waiting_for_review', 'in_review']);

        // Reviewer mulai menyentuh → in_review (pembuat tak bisa Tarik lagi).
        if ($document->status === 'waiting_for_review') {
            $document->update(['status' => 'in_review']);
            $this->audit->log('document.review_start', $document->id);
        }

        $schema = SchemaService::for($document->type);

        // Annotations from previous rounds stay visible during revision (§3.3).
        $priorAnnotations = $document->reviews()
            ->with('annotations')
            ->get()
            ->flatMap->annotations
            ->groupBy('section_key');

        return view('review.show', [
            'document' => $document,
            'schema' => $schema,
            // Dikirim EKSPLISIT — view sengaja tak memberinya nilai bawaan,
            // supaya tahap MD bisa mengirim null untuk menyembunyikan panel AI.
            'aiUrl' => route('review.ai', $document),
            'contentMap' => $document->contentMap(),
            'priorAnnotations' => $priorAnnotations,
            // Tanda ✓/✗ per Tindakan Pengendalian (JSA). Kondisinya diambil dari
            // service yang sama dengan penegakan di server, sehingga layar tak
            // pernah menawarkan bentuk tombol yang kelak ditolak.
            'pakaiVerdict' => $keputusan->pakaiVerdict($document),
            'imageAttachments' => $document->attachments()->where('mime', 'like', 'image/%')->with('comments.user')->get(),
        ]);
    }

    /**
     * Simpan keputusan tinjauan.
     *
     * Isi keputusannya ada di {@see ReviewDecision} — dipakai bersama jalur API
     * aplikasi mobile, supaya alur status & notifikasi tak pernah punya dua
     * salinan yang bisa berbeda.
     */
    public function store(Request $request, Document $document, ReviewDecision $keputusan): RedirectResponse
    {
        $this->authorizeReviewer($request, $document);

        $data = $request->validate([
            // Pada JSA keputusan diturunkan dari tanda ✓/✗, jadi tombolnya tak
            // mengirim `decision` sama sekali.
            'decision' => [$keputusan->pakaiVerdict($document) ? 'nullable' : 'required', 'in:approve,reject'],
            'summary' => 'nullable|string|max:2000',
            'annotations' => 'array',
            'annotations.*.*' => 'nullable|string|max:2000',
            'annotations_ai' => 'array',
            'verdicts' => 'array',
            'verdicts.*' => 'in:sesuai,perlu_revisi',
        ]);
        $data['annotations_ai'] = $request->input('annotations_ai', []);

        $message = $keputusan->simpan($document, $request->user(), $data);

        return redirect()->route('review.index')->with('status', $message);
    }

    /**
     * AI Review Assist (PRD v2 §9). Mengirim isi dokumen ke provider AI dan
     * mengembalikan ringkasan + temuan terstruktur. AI tidak pernah
     * approve/reject — hanya membantu peninjau. Aktif hanya bila AI_ENABLED.
     */
    public function aiAnalyze(Request $request, Document $document, AiReviewerInterface $ai): JsonResponse
    {
        $this->authorizeReviewer($request, $document);

        if (! config('services.ai.enabled') || ! $ai->isEnabled()) {
            return response()->json([
                'enabled' => false,
                'summary' => 'Fitur AI Review sedang dinonaktifkan.',
                'findings' => [],
            ]);
        }

        $result = $ai->review($document, $document->contentMap());
        $this->audit->log('document.ai_review', $document->id, ['findings' => count($result['findings'] ?? [])]);

        return response()->json(array_merge(['enabled' => true], $result));
    }

    /**
     * Batalkan Revisi (v3.1 §4.3): peninjau menarik penolakannya. Dokumen
     * `rejected` → kembali `in_review` (GL periksa ulang; antisipasi reviewer
     * salah tulis). Untuk dokumen tipe B lihat Approval/DocumentController.
     */
    public function cancelRevision(Request $request, Document $document): RedirectResponse
    {
        $this->authorizeReviewer($request, $document, ['rejected']);

        $document->update(['status' => 'in_review']);
        $this->audit->log('document.cancel_revision', $document->id, ['from' => 'rejected']);
        $document->creator?->notify(new \App\Notifications\DocumentNotification(
            $document, "Penolakan dokumen {$document->doc_number} dibatalkan peninjau — sedang ditinjau ulang.", 'bi-arrow-repeat', 'documents.index'
        ));

        return back()->with('status', "Revisi {$document->doc_number} dibatalkan; dokumen ditinjau ulang.");
    }

    /**
     * Aturannya ada di {@see ReviewAccess} — dipakai bersama jalur API, agar
     * pemeriksaan wewenang mustahil berbeda antara web dan aplikasi mobile.
     */
    private function authorizeReviewer(Request $request, Document $document, array $allowedStatuses = ['in_review']): void
    {
        $this->akses->pastikan($request->user(), $document, $allowedStatuses);
    }
}
