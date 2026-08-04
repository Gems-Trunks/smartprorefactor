<?php

namespace App\Http\Controllers;

use App\Models\Document;
use App\Models\Review;
use App\Notifications\DocumentNotification;
use App\Services\Ai\AiReviewerInterface;
use App\Services\AuditService;
use App\Services\SchemaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/**
 * Peninjauan Management Development — tahap KEDUA.
 *
 * MD memeriksa SISTEMATIKA PENULISAN (typo, salah tulis, kalimat tak sesuai),
 * sesudah SH/DH memeriksa SUBSTANSI. Perannya MENJEMBATANI menuju PJO:
 * meloloskan atau mengembalikan, TIDAK menyetujui.
 *
 * Sengaja terpisah dari {@see ReviewController} — tahapnya beda, izinnya beda
 * (`document.review_md`), dan bentuk formulirnya beda (keputusan + catatan,
 * bukan anotasi per-item). Menggabungkan keduanya akan membuat satu controller
 * melayani dua tahap dengan aturan berlainan, dan itu sumber kekeliruan.
 *
 * Akun MD bersifat BERSAMA — dipakai siapa pun di departemen itu.
 */
class MdReviewController extends Controller
{
    /** Dipakai berulang di tiga titik masuk; disatukan agar pesannya tak berbeda-beda. */
    private const BUKAN_TAHAP_MD = 'Dokumen tidak sedang menunggu peninjauan Management Development.';

    public function __construct(private readonly AuditService $audit) {}

    /** Antrean dokumen yang menunggu peninjauan MD (seluruh departemen). */
    public function index(): mixed
    {
        $documents = Document::with('type', 'department', 'creator', 'reviewer')
            ->where('status', 'verifikasi_md')
            ->latest('updated_at')
            ->paginate(15);

        return view('review.md', compact('documents'));
    }

    /**
     * Halaman tinjau MD — memakai VIEW YANG SAMA dengan SH/DH.
     *
     * Pemilik meminta tampilannya sama persis: pratinjau dokumen berdampingan
     * dengan kotak catatan per-bagian, sebab itulah yang memudahkan menelusuri
     * naskah. Yang berbeda hanya teks petunjuk, tujuan formulir, dan ada
     * tidaknya panel AI.
     */
    public function show(Request $request, Document $document): mixed
    {
        abort_unless($document->status === 'verifikasi_md', 403, self::BUKAN_TAHAP_MD);

        $priorAnnotations = $document->reviews()->with('annotations')->get()
            ->flatMap->annotations->groupBy('section_key');

        return view('review.show', [
            'document' => $document,
            'schema' => SchemaService::for($document->type),
            'contentMap' => $document->contentMap(),
            'priorAnnotations' => $priorAnnotations,
            'imageAttachments' => $document->attachments()->where('mime', 'like', 'image/%')->with('comments.user')->get(),

            // --- penyesuaian khusus tahap MD ---
            'backUrl' => route('review.md'),
            'formAction' => route('review.md.store', $document),

            // Tanda ✓/✗ per Tindakan Pengendalian hanya ada pada JSA, sedangkan
            // tahap MD tak pernah menerima JSA (Document::perluTinjauanMd()
            // saat ini hanya SOP). Dikirim tegas `false` supaya tahap ini tak
            // ikut berubah bentuk bila kelak jenis lain masuk ke MD.
            'pakaiVerdict' => false,

            // Panel AI HILANG bila Admin mematikannya untuk akun ini.
            'aiUrl' => $request->user()->ai_review_enabled ? route('review.md.ai', $document) : null,

            'petunjuk' => 'Periksa <strong>cara penulisannya</strong>: typo, salah tulis, kalimat tak sesuai, '
                .'dan teks yang jelas bukan pada tempatnya. Kebenaran isi sudah menjadi bagian peninjau sebelumnya. '
                .'Bila ada satu saja catatan, pilih <strong>Kembalikan untuk Perbaikan</strong>.',

            'labelTolak' => 'Kembalikan untuk Perbaikan',
            'labelLolos' => 'Loloskan ke PJO',
            'konfirmasiTolak' => 'Kembalikan dokumen ke pembuat untuk perbaikan penulisan?',
            'konfirmasiLolos' => 'Loloskan dokumen ke tahap persetujuan PJO?',
        ]);
    }

    /**
     * Keputusan MD.
     *
     * Kosakata keputusannya sengaja SAMA dengan SH/DH (`approve`/`reject`)
     * karena formulirnya memang view yang sama. Memakai istilah berbeda hanya
     * menambah satu terjemahan yang bisa salah tanpa memberi manfaat apa pun.
     *
     * - approve → `pending_approval`, PJO dinotifikasi
     * - reject  → `rejected`, kembali ke pembuat (alasan WAJIB)
     */
    public function store(Request $request, Document $document): RedirectResponse
    {
        abort_unless($document->status === 'verifikasi_md', 403, self::BUKAN_TAHAP_MD);

        $data = $request->validate([
            'decision' => ['required', 'in:approve,reject'],
            // Alasan wajib saat mengembalikan — pembuat harus tahu APA yang
            // perlu diperbaiki, bukan sekadar bahwa dokumennya dikembalikan.
            'summary' => ['nullable', 'required_if:decision,reject', 'string', 'max:2000'],
        ], [
            'summary.required_if' => 'Alasan wajib diisi saat mengembalikan dokumen.',
        ]);

        // Catatan MD menumpang tabel `reviews` yang sudah ada — cukup memuat
        // peninjau, keputusan, dan ringkasan. Tak perlu tabel tersendiri.
        Review::create([
            'document_id' => $document->id,
            'reviewer_id' => $request->user()->id,
            'revision_round' => $document->revision_round,
            'decision' => $data['decision'] === 'approve' ? 'approved' : 'needs_revision',
            'summary' => '[Management Development] '.($data['summary'] ?? 'Sistematika penulisan sesuai.'),
        ]);

        return $data['decision'] === 'approve'
            ? $this->loloskan($document)
            : $this->kembalikan($document, $data['summary']);
    }

    /**
     * Bantuan AI khusus tahap MD — fokus PENULISAN, bukan substansi.
     *
     * Dua saklar harus sama-sama menyala: konfigurasi AI seluruh aplikasi, DAN
     * saklar per-akun yang dipegang Admin. Panel AI memang sudah disembunyikan
     * di layar saat saklarnya mati, tapi pemeriksaan di sini tetap perlu —
     * menyembunyikan tombol bukan pengamanan, permintaan tetap bisa dikirim
     * langsung ke alamatnya.
     *
     * Penyedia AI-nya sama dengan SH/DH; yang membedakan hanya FOKUS yang
     * dikirim — instruksi di dalam prompt. Teks anomali yang tertinggal
     * ("lorem ipsum", "TBD", "asdf") ditandai sebagai temuan KRITIS, sebab
     * dokumen resmi yang terbit membawa teks semacam itu adalah cacat serius.
     */
    public function aiAnalyze(Request $request, Document $document, AiReviewerInterface $ai): JsonResponse
    {
        abort_unless($document->status === 'verifikasi_md', 403, self::BUKAN_TAHAP_MD);

        if (! $request->user()->ai_review_enabled) {
            return response()->json([
                'enabled' => false,
                'summary' => 'Bantuan AI untuk akun ini dimatikan oleh Admin.',
                'findings' => [],
            ], 403);
        }

        if (! config('services.ai.enabled') || ! $ai->isEnabled()) {
            return response()->json([
                'enabled' => false,
                'summary' => 'Fitur AI Review sedang dinonaktifkan.',
                'findings' => [],
            ]);
        }

        $result = $ai->review($document, $document->contentMap(), AiReviewerInterface::FOKUS_PENULISAN);
        $this->audit->log('document.md_ai_review', $document->id, [
            'fokus' => AiReviewerInterface::FOKUS_PENULISAN,
            'findings' => count($result['findings'] ?? []),
        ]);

        return response()->json(array_merge(['enabled' => true], $result));
    }

    private function loloskan(Document $document): RedirectResponse
    {
        $document->update(['status' => 'pending_approval']);
        $this->audit->log('document.md_approve', $document->id);

        $document->approver?->notify(new DocumentNotification(
            $document,
            "Dokumen {$document->doc_number} perlu disetujui.",
            'bi-patch-check',
            'approvals.index'
        ));

        return redirect()->route('review.md')
            ->with('status', "Dokumen {$document->doc_number} diloloskan ke persetujuan.");
    }

    private function kembalikan(Document $document, string $alasan): RedirectResponse
    {
        $document->update(['status' => 'rejected']);
        $this->audit->log('document.md_reject', $document->id);

        $document->creator?->notify(new DocumentNotification(
            $document,
            "Dokumen {$document->doc_number} dikembalikan Management Development: {$alasan}",
            'bi-spellcheck',
            'documents.revisions'
        ));

        return redirect()->route('review.md')
            ->with('status', "Dokumen {$document->doc_number} dikembalikan untuk perbaikan penulisan.");
    }
}
