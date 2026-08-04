<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Concerns\AuthorizesDocumentAccess;
use App\Http\Requests\StoreDocumentRequest;
use App\Models\AuditLog;
use App\Models\Department;
use App\Models\Document;
use App\Models\DocumentType;
use App\Notifications\DocumentNotification;
use App\Services\AuditService;
use App\Services\DocumentNumberService;
use App\Services\DocumentParticipantResolver;
use App\Services\DocumentService;
use App\Services\DocumentWizard;
use App\Services\ReviewerAvailability;
use App\Services\SchemaService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/**
 * PEMBUATAN dokumen: daftar "Status Dokumen", wizard pengisian bertahap,
 * unggahan lampiran, pengiriman untuk ditinjau, penarikan, dan penghapusan draft.
 *
 * Cetak PDF ada di DocumentPdfController (mesinnya di App\Services\Print\PdfRenderer);
 * daur hidup pasca-terbit di DocumentRevisionController; orkestrasi pengisian
 * langkah di App\Services\DocumentWizard.
 */
class DocumentController extends Controller
{
    use AuthorizesDocumentAccess;

    public function __construct(
        private readonly DocumentService $documents,
        private readonly DocumentNumberService $numbering,
        private readonly DocumentWizard $wizard,
    ) {}

    /** "Status Dokumen Saya" — documents the user can see (strict per-dept, D12). */
    public function index(Request $request)
    {
        $user = $request->user();

        // GL "Dokumen Saya" (submenu): SELURUH dokumen BUATANNYA SENDIRI, segala
        // status — agar cocok dgn kartu dashboard "Dokumen Saya" (hapus tetap hanya
        // di draft). PJO/Admin & Non-Staff: hanya yang SEDANG BERPROSES (Berlaku ada
        // di menu "Dokumen Berlaku").
        $glOwnScope = ! $user->can('document.view_all') && $user->can('document.create');

        $query = Document::with('type', 'department', 'creator')->latest();

        if ($glOwnScope) {
            // "Dokumen Saya": semua buatannya KECUALI versi lama yg SEDANG DIREVISI
            // (sudah digantikan draft revisinya) & yg OBSOLETE (ada di Tidak Berlaku).
            //
            // PEMBUAT TAMBAHAN ikut melihatnya di sini (FITUR-BARU-v4 §6). Sebelumnya
            // co-author tercatat di halaman pengesahan tapi tak pernah menerima apa
            // pun — dokumen yang ikut ia susun tak muncul di menu mana pun miliknya.
            $query->where(fn ($q) => $q->where('created_by', $user->id)
                ->orWhereHas('authors', fn ($a) => $a->where('user_id', $user->id)))
                ->whereNotIn('status', ['sedang_direvisi', 'obsolete']);
        } else {
            $query->whereNotIn('status', ['published', 'sedang_direvisi', 'obsolete']);
            // PJO/Admin lihat 7 dept (+filter dept); Non-Staff read-only se-departemen.
            if ($user->can('document.view_all')) {
                if ($dept = $request->input('department_id')) {
                    $query->where('department_id', $dept);
                }
            } else {
                $query->where('department_id', $user->department_id);
            }
        }

        // Search + filter (Fase 7).
        if ($q = $request->input('q')) {
            $query->where(fn ($w) => $w->where('doc_number', 'like', "%{$q}%")->orWhere('title', 'like', "%{$q}%"));
        }
        if ($status = $request->input('status')) {
            $query->where('status', $status);
        }
        if ($type = $request->input('type')) {
            $query->whereHas('type', fn ($t) => $t->where('code', $type));
        }

        return view('documents.index', [
            'documents' => $query->paginate(15)->withQueryString(),
            'filters' => $request->only('q', 'status', 'type', 'department_id'),
            'types' => \App\Models\DocumentType::orderBy('code')->pluck('code'),
            'departments' => $user->can('document.view_all') ? Department::orderBy('code')->get() : collect(),
            // GL "Dokumen Saya" memuat segala status → filter status tampilkan semua.
            'showAllStatuses' => $glOwnScope,
        ]);
    }

    /**
     * "Dokumen Baru — Langkah 1" (Task 2.3). The document type is chosen from
     * the sidebar dropdown and passed as ?type=CODE; the form itself no longer
     * has a type selector. Inactive types (schema not ready) show a notice.
     */
    public function create(Request $request)
    {
        $user = $request->user();
        $typeCode = strtoupper($request->query('type', 'SOP'));
        $type = DocumentType::where('code', $typeCode)->first();

        abort_if(! $type, 404, "Jenis dokumen {$typeCode} tidak dikenal.");

        // Schema not ready yet (IK/SP/JSA await samples).
        if (! $type->is_active || empty($type->schema_json['steps'] ?? [])) {
            return view('documents.unavailable', ['type' => $type]);
        }

        // Non-admins are locked to their own department; admin may pick any.
        $canChooseDept = $user->can('document.view_all');
        $departments = $canChooseDept ? Department::orderBy('code')->get() : Department::where('id', $user->department_id)->get();
        $defaultDept = $departments->firstWhere('id', $user->department_id) ?? $departments->first();

        $numberPreview = $defaultDept ? $this->numbering->generate($type, $defaultDept) : '—';

        return view('documents.create', compact('type', 'departments', 'defaultDept', 'canChooseDept', 'numberPreview'));
    }

    public function store(StoreDocumentRequest $request): RedirectResponse
    {
        $user = $request->user();
        $type = DocumentType::findOrFail($request->document_type_id);

        abort_unless($type->is_active, 422, 'Jenis dokumen ini belum tersedia.');

        // Enforce department scope: non-admins can only create for their own dept.
        $departmentId = $user->can('document.view_all') ? $request->department_id : $user->department_id;
        $department = Department::findOrFail($departmentId);

        $document = $this->documents->createDraft(
            creator: $user,
            type: $type,
            department: $department,
            title: $request->title,
            manualNumber: $request->boolean('doc_number_manual') ? $request->doc_number : null,
        );

        return redirect()->route('documents.edit', $document)
            ->with('status', "Draft dibuat dengan nomor {$document->doc_number}. Lanjutkan pengisian.");
    }

    /**
     * Menolak peninjau yang sedang PENUH atau OFF (FITUR-BARU-v4 §6).
     *
     * Diperiksa hanya saat pilihannya BERUBAH. Peninjau yang mengajukan off
     * SESUDAH ditunjuk tetap memegang dokumennya — kalau setiap penyimpanan
     * langkah ikut memeriksa, dokumen yang sah mendadak gagal disimpan dengan
     * pesan yang membingungkan pembuatnya.
     *
     * Pilihan yang ditolak dikembalikan ke nilai lama di dalam request, jadi
     * `persistStep` tetap menyimpan isi langkah ini tanpa ikut menyimpan
     * peninjau yang tak sah. Ini penjaga SISI SERVER; `disabled` di papan hanya
     * lapis pertama.
     */
    private function saringPeninjauTakTersedia(Request $request, Document $document): ?string
    {
        $sections = $request->input('sections', []);
        $key = array_key_exists('peninjau_penyetuju', $sections) ? 'peninjau_penyetuju' : 'peninjau';
        $baru = $sections[$key] ?? null;

        if (! $baru || (int) $baru === (int) $document->reviewer_id) {
            return null;
        }

        // Id ngawur bukan urusan di sini — DocumentParticipantResolver yang
        // menolaknya saat Kirim.
        $user = \App\Models\User::find($baru);
        if (! $user) {
            return null;
        }

        $ketersediaan = app(ReviewerAvailability::class)->untuk(collect([$user]), $document)[$user->id];
        if ($ketersediaan['tersedia']) {
            return null;
        }

        $sections[$key] = $document->reviewer_id;
        $request->merge(['sections' => $sections]);

        return "{$user->name} belum bisa dipilih sebagai peninjau — {$ketersediaan['alasan']}. Pilihan sebelumnya dipertahankan; isi langkah ini tetap tersimpan.";
    }

    /**
     * Peninjau dokumen ini sudah mencapai batas beban? (FITUR-BARU-v4 §6)
     *
     * Dipanggil saat KIRIM. Dokumen ini sendiri tak ikut dihitung — ia baru
     * akan masuk antrean, jadi menghitungnya akan membuat dokumen kedua selalu
     * tertolak pada batas 2.
     *
     * @return string|null pesan penolakan, atau null bila masih muat
     */
    private function tolakBilaPeninjauPenuh(Document $document): ?string
    {
        $batas = (int) config('smartpro.peninjau.batas_dokumen', 2);

        if ($batas <= 0 || ! $document->reviewer_id) {
            return null;
        }

        $beban = app(ReviewerAvailability::class)
            ->bebanPeninjau([$document->reviewer_id], $document)[$document->reviewer_id] ?? 0;

        if ($beban < $batas) {
            return null;
        }

        $nama = $document->reviewer?->name ?? 'Peninjau yang dipilih';

        return "{$nama} sudah memegang {$beban} dokumen — batasnya {$batas}. Pilih peninjau lain, atau tunggu sampai salah satu dokumennya selesai ditinjau.";
    }

    /** Halaman detail dokumen + timeline vertikal riwayat dari audit_logs (v3.1 §9). */
    public function show(Request $request, Document $document)
    {
        $this->authorizeView($request, $document);

        $timeline = \App\Models\AuditLog::where('document_id', $document->id)
            ->with('user')->orderBy('created_at')->get();

        // Masukan lapangan (FITUR-BARU-v4 §3). SH/DH — yang berwenang menindak —
        // melihat semuanya; Non-Staff hanya masukan MILIKNYA beserta balasannya.
        //
        $user = $request->user();
        $bolehMenindak = $user->can('document.request_revision');
        $masukan = $document->feedback()->with('user', 'replier')
            ->unless($bolehMenindak, fn ($q) => $q->where('user_id', $user->id))
            ->latest()->get();

        // Ditandai dibaca SESUDAH diambil, supaya yang benar-benar baru masih
        // tersorot di kunjungan ini. Lencana tetap hidup sampai masukannya
        // ditindak (DocumentFeedback::scopeBelumDitindak).
        //
        // HANYA orang sedepartemen yang menghabiskan penanda "baru". PJO & Admin
        // memegang izin yang sama tapi melihat 7 departemen; kalau mereka ikut
        // menandai, SH yang seharusnya menindak kehilangan sorotannya hanya
        // karena dokumennya sempat dibuka orang lain.
        if ($bolehMenindak && $document->department_id === $user->department_id) {
            $document->feedback()->where('status', 'baru')->update(['status' => 'dibaca']);
        }

        $document->load('creator', 'reviewer', 'approver', 'department', 'type');

        return view('documents.show', [
            'document' => $document,
            'timeline' => $timeline,
            'masukan' => $masukan,
            // Keterangan "pembuat sedang off" di modal Ajukan Revisi (§6).
            'ketersediaanPembuat' => $document->creator
                ? app(ReviewerAvailability::class)->untuk(collect([$document->creator]))
                : [],
        ]);
    }

    /** 2-step wizard — renders the current step's fields from the schema (PRD v2 §4). */
    public function edit(Request $request, Document $document)
    {
        $this->authorizeView($request, $document);

        $schema = SchemaService::for($document->type);
        $editable = $this->isEditable($document, $request);

        // Draft revisi Tipe B punya SATU langkah ekstra di akhir: form log revisi
        // (lembar CATATAN REVISI). Simpan/Kirim pindah ke langkah itu. JSA
        // dikecualikan — lihat Document::usesRevisionLog().
        $totalSteps = $schema->stepCount() + ($document->usesRevisionLog() ? 1 : 0);

        // Read-only viewers navigate via ?view_step (no DB write) — cegah bug 403
        // saat tombol Kembali di dokumen non-draft (v3.1 §6 bug fix).
        $currentStep = $editable
            ? $document->current_step
            : (int) $request->query('view_step', $document->current_step);
        $currentStep = max(1, min($currentStep, $totalSteps));

        // Reviewer feedback stays visible during revision (§3.3). Dua lapis:
        // rangkuman (summary) + anotasi per-item.
        $reviews = $document->reviews()->with('annotations')->latest()->get();
        $annotations = $reviews->flatMap->annotations->groupBy('section_key');
        $reviewSummary = $reviews->firstWhere('decision', 'needs_revision')?->summary;

        $candidates = $this->wizard->userPickerCandidates($schema, $document);

        return view('documents.edit', [
            'document' => $document,
            'schema' => $schema,
            'currentStep' => $currentStep,
            'totalSteps' => $totalSteps,
            'contentMap' => $document->contentMap(),
            'editable' => $editable,
            'candidates' => $candidates,
            // Beban & jadwal tiap kandidat peninjau/penyetuju — dipakai papan
            // ketersediaan menggantikan dropdown (FITUR-BARU-v4 §6).
            'ketersediaan' => app(ReviewerAvailability::class)->untukPicker($candidates, $document),
            'userValues' => $this->wizard->userPickerValues($document),
            'annotations' => $annotations,
            'reviewSummary' => $reviewSummary,
        ]);
    }

    /**
     * Persist one wizard step. Handles Back / Langkah Berikutnya / Simpan / Kirim.
     * Content sections go to value_json; user_picker sections map to the
     * reviewer/approver columns and document_authors.
     */
    public function saveStep(Request $request, Document $document): RedirectResponse
    {
        $this->authorizeView($request, $document);
        abort_unless($this->isEditable($document, $request), 403, 'Dokumen tidak dapat diedit pada status ini.');

        $schema = SchemaService::for($document->type);
        $totalSteps = $schema->stepCount() + ($document->usesRevisionLog() ? 1 : 0);
        $step = (int) $request->input('step', $document->current_step);
        $action = $request->input('action', 'next');

        // Peninjau yang penuh/off tak boleh DITUGASI (FITUR-BARU-v4 §6). Disaring
        // SEBELUM disimpan, tapi isi langkahnya tetap dipersist — pengguna tak
        // boleh kehilangan ketikannya hanya karena salah pilih orang.
        $tolakan = $this->saringPeninjauTakTersedia($request, $document);

        // Langkah virtual (log revisi) berada DI LUAR schema — dipersist terpisah.
        if ($step > $schema->stepCount() && $document->usesRevisionLog()) {
            $this->wizard->persistRevisionLog($request, $document);
        } else {
            $this->wizard->persistStep($request, $schema, $step, $document);
        }

        if ($tolakan) {
            return back()->with('error', $tolakan);
        }

        // Kirim: validate the flow participants then move to review.
        if ($action === 'submit') {
            if (! $document->reviewer_id || ! $document->approver_id) {
                return back()->with('error', 'Peninjau dan Penyetuju wajib dipilih sebelum mengirim.');
            }

            // Peninjau & penyetuju harus sesuai matriks (jenis + dept + SHE/Plant).
            $resolver = app(DocumentParticipantResolver::class);
            if (! $resolver->isValidReviewer($document, $document->reviewer_id) || ! $resolver->isValidApprover($document, $document->approver_id)) {
                return back()->with('error', 'Peninjau/Penyetuju tidak sesuai aturan untuk jenis & departemen dokumen ini.');
            }

            // Batas beban ditegakkan LAGI di sini, dan inilah penjagaan yang
            // sebenarnya (FITUR-BARU-v4 §6). `reviewer_id` sudah ditulis sejak
            // dokumen masih draft, jadi menunjuk satu SH di BEBERAPA draft
            // sekaligus lolos pemeriksaan saat pemilihan — saat itu bebannya
            // memang masih nol. Batasnya baru benar-benar terasa ketika dokumen
            // MASUK antrean orangnya, yaitu di sini.
            //
            // Yang diperiksa HANYA batasnya, BUKAN status off: peninjau yang
            // mengajukan off sesudah ditunjuk tetap memegang dokumennya, jadi
            // memeriksa off di sini justru menggagalkan dokumen yang sah.
            if ($penuh = $this->tolakBilaPeninjauPenuh($document)) {
                return back()->with('error', $penuh);
            }

            // Resubmitting a rejected doc is a new revision round (Tipe A).
            if ($document->status === 'rejected') {
                $document->revision_round++;
            }

            // waiting_for_review (BUKAN in_review): GL masih bisa MENARIK dokumen
            // selama peninjau belum membukanya (review.show → in_review).
            $document->status = 'waiting_for_review';
            $document->submitted_at = now();
            $document->save();

            app(\App\Services\AuditService::class)->log('document.submit', $document->id, ['status' => 'waiting_for_review', 'round' => $document->revision_round]);
        $document->reviewer?->notify(new \App\Notifications\DocumentNotification(
            $document, "Dokumen {$document->doc_number} perlu ditinjau.", 'bi-clipboard-check', 'review.index'
        ));

            return redirect()->route('documents.index')->with('status', "Dokumen {$document->doc_number} dikirim untuk ditinjau.");
        }

        // Simpan: keep as draft, return to index.
        if ($action === 'save') {
            $document->save();

            return redirect()->route('documents.index')->with('status', "Dokumen {$document->doc_number} disimpan sebagai draft.");
        }

        // Back / Next navigation.
        $target = $action === 'back' ? $step - 1 : $step + 1;
        $document->current_step = max(1, min($target, $totalSteps));
        $document->save();

        // Preview tetap terbawa antar langkah (revisi #2) — panel tidak kosong.
        return redirect()->route('documents.edit', [$document, 'preview' => 1])->with('status', "Langkah {$step} tersimpan.");
    }

    /** Autosave (D7) — persists text sections for the current step without navigating. */
    public function autosave(Request $request, Document $document)
    {
        $this->authorizeView($request, $document);

        if (! $this->isEditable($document, $request)) {
            return response()->json(['ok' => false], 422);
        }

        $schema = SchemaService::for($document->type);
        $step = (int) $request->input('step', $document->current_step);
        $sections = $request->input('sections', []);

        // Langkah virtual "Log Revisi" (di luar schema) — autosave tersendiri.
        if ($step > $schema->stepCount() && $document->usesRevisionLog()) {
            $this->wizard->persistRevisionLog($request, $document);

            return response()->json(['ok' => true, 'saved_at' => now()->format('H:i').' WITA']);
        }

        foreach ($schema->sectionsForStep($step) as $section) {
            if (($section['type'] ?? '') === 'user_picker') {
                continue; // relationship-backed, saved on step submit
            }
            $this->documents->saveSection($document, $section['key'], $this->wizard->cleanValue($section['type'] ?? 'text', $sections[$section['key']] ?? null));
        }

        return response()->json(['ok' => true, 'saved_at' => now()->format('H:i').' WITA']);
    }

    /**
     * Unggah satu foto lampiran secara langsung (AJAX) saat dipilih, lalu
     * kembalikan path tersimpan. Path itu disimpan di hidden input pada form,
     * sehingga Preview cukup memuat ulang iframe (tanpa reload halaman) dan
     * foto tidak hilang saat pindah langkah.
     */
    public function uploadAttachment(Request $request, Document $document)
    {
        $this->authorizeView($request, $document);

        if (! $this->isEditable($document, $request)) {
            return response()->json(['ok' => false, 'message' => 'Dokumen tidak dapat diedit.'], 422);
        }

        $validated = $request->validate([
            'image' => ['required', 'image', 'mimes:jpeg,png', 'max:2048'],
            'section' => ['required', 'string'],
        ]);

        $dept = $document->department->code;
        $jenis = $document->type->code;
        $uploaded = $validated['image'];

        $filename = uniqid('img_').'.'.$uploaded->getClientOriginalExtension();
        $path = $uploaded->storeAs("lampiran/{$dept}/{$jenis}", $filename, 'public');

        $document->attachments()->create([
            'section_key' => $validated['section'],
            'path' => $path,
            'original_name' => $uploaded->getClientOriginalName(),
            'mime' => $uploaded->getMimeType(),
            'size' => $uploaded->getSize(),
        ]);

        return response()->json(['ok' => true, 'path' => $path, 'url' => \Illuminate\Support\Facades\Storage::url($path)]);
    }

    /** Kirim dari index — draft menjadi in_review bila peninjau & penyetuju sudah dipilih. */
    public function submit(Request $request, Document $document): RedirectResponse
    {
        $this->authorizeView($request, $document);
        // draft = kirim awal; rejected = kirim ulang setelah revisi (Tipe A).
        abort_unless($this->isEditable($document, $request) && in_array($document->status, ['draft', 'rejected'], true), 403);

        if (! $document->reviewer_id || ! $document->approver_id) {
            return redirect()->route('documents.edit', $document)
                ->with('error', 'Lengkapi Peninjau dan Penyetuju di Langkah 2 sebelum mengirim.');
        }

        // Peninjau & penyetuju harus sesuai matriks (jenis + dept + SHE/Plant).
        $resolver = app(DocumentParticipantResolver::class);
        if (! $resolver->isValidReviewer($document, $document->reviewer_id) || ! $resolver->isValidApprover($document, $document->approver_id)) {
            return redirect()->route('documents.edit', $document)
                ->with('error', 'Peninjau/Penyetuju tidak sesuai aturan untuk jenis & departemen dokumen ini.');
        }

        // Resubmitting a rejected document starts a new revision round.
        if ($document->status === 'rejected') {
            $document->revision_round++;
        }

        $document->status = 'waiting_for_review';
        $document->submitted_at = now();
        $document->save();
        app(\App\Services\AuditService::class)->log('document.submit', $document->id, ['status' => 'waiting_for_review', 'round' => $document->revision_round]);
        $document->reviewer?->notify(new \App\Notifications\DocumentNotification(
            $document, "Dokumen {$document->doc_number} perlu ditinjau.", 'bi-clipboard-check', 'review.index'
        ));

        return redirect()->route('documents.index')->with('status', "Dokumen {$document->doc_number} dikirim untuk ditinjau.");
    }

    /** Tarik (withdraw) — hanya saat waiting_for_review (belum disentuh peninjau) → kembali draft (v3.1 §4.1). */
    public function withdraw(Request $request, Document $document): RedirectResponse
    {
        $this->authorizeView($request, $document);
        abort_unless($document->created_by === $request->user()->id || $request->user()->can('document.view_all'), 403);
        abort_unless($document->status === 'waiting_for_review', 403, 'Hanya dokumen yang menunggu tinjauan yang bisa ditarik.');

        $document->update(['status' => 'draft']);
        app(\App\Services\AuditService::class)->log('document.withdraw', $document->id);

        return redirect()->route('documents.index')->with('status', "Dokumen {$document->doc_number} ditarik kembali ke draft.");
    }

    /** Hapus (soft delete) — hanya draft milik sendiri / admin. */
    public function destroy(Request $request, Document $document): RedirectResponse
    {
        $this->authorizeView($request, $document);

        // Draft → pemilik/admin; Tidak Berlaku (obsolete) → yang berhak kelola revisi
        // (cleanup dokumen lama, v2 Fase D).
        $draftOwner = $this->isEditable($document, $request) && $document->status === 'draft';
        $obsoleteCleaner = $document->status === 'obsolete' && $request->user()->can('document.request_revision');
        abort_unless($draftOwner || $obsoleteCleaner, 403, 'Hanya draft (pemilik) atau dokumen Tidak Berlaku yang bisa dihapus.');

        $back = $document->status === 'obsolete' ? 'documents.obsolete' : 'documents.index';
        $document->delete();
        app(\App\Services\AuditService::class)->log('document.delete', $document->id);

        return redirect()->route($back)->with('status', 'Dokumen dihapus.');
    }
}
