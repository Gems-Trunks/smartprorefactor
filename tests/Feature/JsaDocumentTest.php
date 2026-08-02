<?php

namespace Tests\Feature;

use App\Models\DocumentType;
use App\Models\User;
use App\Services\DocumentService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class JsaDocumentTest extends TestCase
{
    use DatabaseTransactions;

    public function test_jsa_type_is_active_and_landscape(): void
    {
        $jsa = DocumentType::where('code', 'JSA')->firstOrFail();
        $this->assertTrue((bool) $jsa->is_active);
        $this->assertSame('landscape', $jsa->schema_json['orientation'] ?? null);
        $this->assertSame('documents.print.render-jsa', $jsa->schema_json['print_view'] ?? null);
    }

    public function test_nested_analisa_is_saved_and_cleaned(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $doc = app(DocumentService::class)->createDraft($gl, $type, $gl->department, 'Perbaikan Tower Radio');
        $doc->update(['current_step' => 2]);

        $this->actingAs($gl)->post(route('documents.saveStep', $doc), [
            'step' => 2,
            'action' => 'save',
            'sections' => [
                'analisa' => [
                    [
                        'langkah' => 'Persiapan alat',
                        'bahaya' => [
                            ['risiko' => 'Terjatuh', 'pengendalian' => ['Body harness', '', 'Lifeline']],
                            ['risiko' => '', 'pengendalian' => ['']], // kosong → dibuang
                        ],
                    ],
                    ['langkah' => '', 'bahaya' => [['risiko' => '', 'pengendalian' => ['']]]], // kosong → dibuang
                ],
            ],
        ])->assertRedirect();

        $analisa = $doc->refresh()->contentMap()['analisa'] ?? null;

        $this->assertIsArray($analisa);
        $this->assertCount(1, $analisa, 'langkah kosong dibuang');
        $this->assertSame('Persiapan alat', $analisa[0]['langkah']);
        $this->assertCount(1, $analisa[0]['bahaya'], 'bahaya kosong dibuang');
        $this->assertSame(['Body harness', 'Lifeline'], $analisa[0]['bahaya'][0]['pengendalian'], 'pengendalian kosong dibuang');
    }

    public function test_jsa_pdf_renders(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $doc = app(DocumentService::class)->createDraft($gl, $type, $gl->department, 'Uji JSA PDF');
        $doc->contents()->create(['section_key' => 'analisa', 'value_json' => [
            ['langkah' => 'Langkah A', 'bahaya' => [['risiko' => 'Risiko A', 'pengendalian' => ['Kendali A']]]],
        ]]);

        $this->actingAs($gl)->get(route('documents.pdf', $doc))->assertOk();
    }

    /**
     * v3 rev — GL SHE/Plant benar-benar bisa MEMBUKA peninjauan JSA dari dept
     * lain, tapi tetap DITOLAK untuk jenis dokumen lain meski URL-nya ditempel
     * langsung (batas jenis ditegakkan ReviewController, bukan hanya gate rute).
     */
    public function test_she_group_leader_reviews_jsa_but_not_sop(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();          // ICTMD, pembuat
        $glShe = User::where('nrp', 'GLSHE-0001')->firstOrFail();    // SHE, peninjau JSA
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();
        $this->assertTrue($glShe->canReviewJsa(), 'prasyarat: GL SHE boleh meninjau JSA');

        $peserta = ['reviewer_id' => $glShe->id, 'approver_id' => $pjo->id, 'status' => 'waiting_for_review'];

        $jsa = app(DocumentService::class)->createDraft(
            $gl, DocumentType::where('code', 'JSA')->firstOrFail(), $gl->department, 'JSA Ditinjau GL SHE'
        );
        $jsa->contents()->create(['section_key' => 'analisa', 'value_json' => [
            ['langkah' => 'Langkah', 'bahaya' => [['risiko' => 'Risiko', 'pengendalian' => ['Kendali']]]],
        ]]);
        $jsa->update($peserta);

        // JSA: boleh dibuka DAN diputuskan.
        $this->actingAs($glShe)->get(route('review.show', $jsa))->assertOk();
        $this->actingAs($glShe)->post(route('review.store', $jsa), ['decision' => 'approve'])->assertRedirect();
        $this->assertSame('pending_approval', $jsa->refresh()->status, 'GL SHE meloloskan JSA');

        // SOP: ditolak walau namanya dipasang sbg peninjau (URL ditempel langsung).
        $sop = app(DocumentService::class)->createDraft(
            $gl, DocumentType::where('code', 'SOP')->firstOrFail(), $gl->department, 'SOP Bukan Wewenang GL'
        );
        $sop->update($peserta);

        $this->actingAs($glShe)->get(route('review.show', $sop))->assertForbidden();
        $this->actingAs($glShe)->post(route('review.store', $sop), ['decision' => 'approve'])->assertForbidden();
    }

    /**
     * Tanda ✓/✗ per pengendalian DIHAPUS dari peninjauan (permintaan pemilik —
     * penandaan dilakukan MANUAL di lembar cetak): halaman tinjau tak lagi punya
     * kontrolnya, dan mengirim `checklist` pun tidak menyimpan apa pun. Kotak
     * centang di PDF tetap ada (kosong) agar bisa dicentang tangan.
     */
    public function test_jsa_review_has_no_check_cross_controls(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $doc = app(DocumentService::class)->createDraft($gl, $type, $gl->department, 'JSA Tanpa Checklist');
        $doc->contents()->create(['section_key' => 'analisa', 'value_json' => [
            ['langkah' => 'L A', 'bahaya' => [['risiko' => 'R', 'pengendalian' => ['K1', 'K2']]]],
        ]]);
        $doc->update([
            'reviewer_id' => $sh->id,
            'approver_id' => User::where('nrp', 'PJO-0001')->firstOrFail()->id,
            'status' => 'in_review',
        ]);

        // Halaman tinjau: tanpa toolbar & tanpa tombol tanda per pengendalian;
        // kotak catatan per-item tetap ada (peninjauan nested tak berubah).
        $html = $this->actingAs($sh)->get(route('review.show', $doc))->assertOk()->getContent();
        $this->assertStringNotContainsString('Centang semua', $html, 'toolbar checklist dihapus');
        $this->assertStringNotContainsString('Silang semua', $html, 'toolbar checklist dihapus');
        $this->assertStringNotContainsString('name="checklist[', $html, 'input checklist dihapus');
        $this->assertStringContainsString('annotations[analisa][L0-B0-P0]', $html, 'catatan per pengendalian tetap ada');

        // Kiriman `checklist` (mis. dari cache form lama) diabaikan total.
        $this->actingAs($sh)->post(route('review.store', $doc), [
            'decision' => 'approve',
            'checklist' => ['L0-B0-P0' => 'check'],
        ])->assertRedirect();

        $this->assertArrayNotHasKey('jsa_checklist', $doc->refresh()->contentMap(), 'tanda tidak disimpan lagi');
    }
}
