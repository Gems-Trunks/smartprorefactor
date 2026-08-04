<?php

namespace Tests\Feature;

use App\Models\Document;
use App\Models\DocumentFeedback;
use App\Models\DocumentType;
use App\Models\User;
use App\Services\DocumentService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

/**
 * Masukan lapangan Non-Staff (FITUR-BARU-v4 §3) dan pengadopsiannya menjadi
 * alasan revisi (§4 & §5).
 *
 * Yang dikunci di sini: batas siapa boleh memberi masukan (Non-Staff, dokumen
 * BERLAKU, departemen sendiri), kewajiban mengisi alasan saat Ajukan Revisi,
 * dan ketertelusuran masukan → dokumen revisi.
 */
class DocumentFeedbackTest extends TestCase
{
    use DatabaseTransactions;

    private function dokumenBerlaku(User $gl, string $judul = 'SOP Uji Masukan'): Document
    {
        $type = DocumentType::where('code', 'SOP')->firstOrFail();
        $doc = app(DocumentService::class)->createDraft($gl, $type, $gl->department, $judul);
        $doc->update(['status' => 'published', 'published_at' => now()]);

        return $doc->refresh();
    }

    public function test_non_staff_mengirim_masukan_dan_sh_diberi_tahu(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl);

        $this->actingAs($nonStaff)
            ->post(route('documents.feedback.store', $doc), ['isi' => 'Langkah 5 tidak sesuai kondisi pit.'])
            ->assertRedirect();

        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();
        $this->assertSame('baru', $masukan->status);
        $this->assertSame($nonStaff->id, $masukan->user_id);
        $this->assertMatchesRegularExpression('/^MSK-\d{4}-\d{4}$/', $masukan->feedback_number);

        // SH departemen itulah yang berwenang menindak → dialah yang dinotifikasi.
        Notification::assertSentTo($sh, \App\Notifications\DocumentNotification::class);
    }

    public function test_masukan_ditolak_bila_bukan_non_staff_beda_dept_atau_dokumen_belum_berlaku(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl);

        // GL punya kanalnya sendiri (menyusun dokumen) — bukan kanal masukan.
        $this->actingAs($gl)
            ->post(route('documents.feedback.store', $doc), ['isi' => 'Coba dari GL.'])
            ->assertForbidden();

        // Departemen lain: masukan ditujukan ke SH/DH departemen dokumen itu.
        $she = \App\Models\Department::where('code', 'SHE')->firstOrFail();
        $docSHE = Document::create([
            'doc_number' => 'PPA-ADRO-SOP-SHE-99', 'doc_number_temp' => 'PPA-ADRO-SOP-SHE-99',
            'document_type_id' => $doc->document_type_id, 'department_id' => $she->id,
            'title' => 'SOP Dept Lain', 'status' => 'published', 'created_by' => $gl->id,
        ]);
        $this->actingAs($nonStaff)
            ->post(route('documents.feedback.store', $docSHE), ['isi' => 'Coba lintas dept.'])
            ->assertForbidden();

        // Draft: belum ada yang bisa menindaklanjuti masukannya.
        $draft = app(DocumentService::class)->createDraft($gl, $doc->type, $gl->department, 'SOP Draft');
        $this->actingAs($nonStaff)
            ->post(route('documents.feedback.store', $draft), ['isi' => 'Coba di draft.'])
            ->assertForbidden();

        // Dihitung per dokumen, bukan `DocumentFeedback::count()`: DB pengembangan
        // bisa sudah berisi masukan sungguhan dari penelusuran manual.
        $this->assertSame(0, DocumentFeedback::whereIn('document_id', [$doc->id, $docSHE->id, $draft->id])->count());
    }

    /** §4 — Ajukan Revisi tanpa alasan DAN tanpa masukan yang dicentang ditolak. */
    public function test_ajukan_revisi_wajib_beralasan(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl);

        $this->actingAs($sh)
            ->post(route('documents.requestRevision', $doc))
            ->assertSessionHasErrors('alasan');

        $this->assertSame('published', $doc->refresh()->status, 'dokumen tak jadi direvisi');
        $this->assertSame(1, Document::where('doc_number', $doc->doc_number)->count(), 'tak ada draft revisi yang lahir');
    }

    /** §5 — masukan yang dicentang jadi alasan revisi, berstatus diadopsi & tertaut. */
    public function test_masukan_yang_dicentang_menjadi_alasan_revisi(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl);

        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Alat pelindung kurang disebut.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        $this->actingAs($sh)->post(route('documents.requestRevision', $doc), [
            'alasan' => 'Menyesuaikan APD.',
            'masukan' => [$masukan->id],
        ])->assertRedirect();

        $revisi = Document::where('doc_number', $doc->doc_number)->where('id', '!=', $doc->id)->firstOrFail();

        $masukan->refresh();
        $this->assertSame('diadopsi', $masukan->status);
        $this->assertSame($revisi->id, $masukan->revision_document_id, 'masukan tertaut ke dokumen revisinya');
        $this->assertSame($sh->id, $masukan->replied_by);

        // Alasan terbaca pembuat di form revisi (dipakai sbg "Rangkuman Peninjau").
        $rangkuman = $revisi->reviews()->where('decision', 'needs_revision')->value('summary');
        $this->assertStringContainsString('Menyesuaikan APD.', $rangkuman);
        $this->assertStringContainsString($masukan->feedback_number, $rangkuman);
        $this->assertStringContainsString('Alat pelindung kurang disebut.', $rangkuman);

        // Pengirimnya diberi tahu masukannya berujung ke mana.
        Notification::assertSentTo($nonStaff, \App\Notifications\DocumentNotification::class);
    }

    /** Masukan boleh jadi SATU-SATUNYA alasan — pengaju tak perlu menulis ulang. */
    public function test_masukan_saja_sudah_cukup_sebagai_alasan(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl);

        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Nomor telepon darurat sudah berubah.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        $this->actingAs($sh)->post(route('documents.requestRevision', $doc), ['masukan' => [$masukan->id]])
            ->assertSessionHasNoErrors();

        $this->assertSame('diadopsi', $masukan->refresh()->status);
    }

    public function test_sh_membalas_dan_menutup_masukan_tanpa_revisi(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl);

        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Usul ganti istilah.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        $this->actingAs($sh)->post(route('documents.feedback.respond', $masukan), ['balasan' => 'Istilah sudah sesuai standar terbaru.'])
            ->assertRedirect();

        $masukan->refresh();
        $this->assertSame('ditolak', $masukan->status);
        $this->assertSame('Istilah sudah sesuai standar terbaru.', $masukan->balasan);
        $this->assertSame($sh->id, $masukan->replied_by);
        $this->assertNotNull($masukan->replied_at);

        // Non-Staff tak boleh membalas masukan siapa pun.
        $this->actingAs($nonStaff)->post(route('documents.feedback.respond', $masukan), ['balasan' => 'Coba balas sendiri.'])
            ->assertForbidden();
    }

    /**
     * A1 — masukan departemen lain BUKAN urusan SH mana pun.
     *
     * Izin `document.request_revision` dipegang SEMUA SH/DH, jadi tanpa batas
     * departemen seorang SH bisa membalas — dan MENUTUP — masukan atas dokumen
     * departemen orang lain.
     */
    public function test_sh_departemen_lain_tak_boleh_membalas_masukan(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $shLain = User::where('nrp', 'SHEHS-0001')->firstOrFail();   // Section Head SHE
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        $doc = $this->dokumenBerlaku($gl, 'SOP Batas Departemen');
        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Perlu diperjelas.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        $this->actingAs($shLain)
            ->post(route('documents.feedback.respond', $masukan), ['balasan' => 'Coba dari dept lain.'])
            ->assertForbidden();
        $this->assertNull($masukan->refresh()->balasan, 'balasan tak boleh tertulis');

        // PJO memang lintas 7 departemen — ia tetap boleh.
        $this->actingAs($pjo)
            ->post(route('documents.feedback.respond', $masukan), ['balasan' => 'Sudah sesuai.'])
            ->assertRedirect();
        $this->assertSame('ditolak', $masukan->refresh()->status);
    }

    /** A3 — masukan yang sudah ditindak tak boleh ditimpa lewat POST langsung. */
    public function test_masukan_yang_sudah_ditindak_tak_bisa_dibalas_ulang(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();

        $doc = $this->dokumenBerlaku($gl, 'SOP Sudah Ditindak');
        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Langkah 3 keliru.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        // Diadopsi jadi bahan revisi → sudah selesai.
        $this->actingAs($sh)->post(route('documents.requestRevision', $doc), ['masukan' => [$masukan->id]]);
        $this->assertSame('diadopsi', $masukan->refresh()->status);

        $this->actingAs($sh)
            ->post(route('documents.feedback.respond', $masukan), ['balasan' => 'Menimpa jejak adopsi.'])
            ->assertForbidden();

        $masukan->refresh();
        $this->assertSame('diadopsi', $masukan->status, 'status adopsi tetap utuh');
        $this->assertNotNull($masukan->revision_document_id, 'tautan ke dokumen revisi tak hilang');
    }

    /**
     * A4 — masukan yang belum dijawab TIDAK boleh lenyap saat revisi disahkan.
     *
     * Ia menempel ke versi lama; begitu versi itu jadi `obsolete` ia hilang dari
     * halaman Dokumen Berlaku dan tak muncul di versi baru — pengirimnya tak
     * pernah dijawab.
     */
    public function test_masukan_belum_ditindak_ikut_pindah_ke_versi_baru(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        $doc = $this->dokumenBerlaku($gl, 'SOP Masukan Menyeberang');
        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Belum dijawab siapa pun.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        // Revisi diajukan TANPA mengadopsi masukan itu.
        $this->actingAs($sh)->post(route('documents.requestRevision', $doc), ['alasan' => 'Alasan lain.']);
        $revisi = Document::where('doc_number', $doc->doc_number)->where('id', '!=', $doc->id)->firstOrFail();

        // Revisi disahkan → versi lama jadi obsolete.
        $revisi->update(['reviewer_id' => $sh->id, 'approver_id' => $pjo->id, 'status' => 'pending_approval']);
        $this->actingAs($pjo)->post(route('approvals.store', $revisi), ['decision' => 'approve'])->assertRedirect();

        $this->assertSame('obsolete', $doc->refresh()->status);
        $this->assertSame($revisi->id, $masukan->refresh()->document_id,
            'masukan yang belum dijawab ikut ke versi yang kini Berlaku');
        $this->assertSame('baru', $masukan->status, 'statusnya tak berubah — hanya pindah versi');
    }

    /** A6 — hanya orang sedepartemen yang menghabiskan penanda "baru". */
    public function test_pjo_membuka_dokumen_dept_lain_tak_menghabiskan_penanda_baru(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();   // tanpa departemen

        $doc = $this->dokumenBerlaku($gl, 'SOP Penanda Baru');
        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Masih baru.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        $this->actingAs($pjo)->get(route('documents.show', $doc))->assertOk();
        $this->assertSame('baru', $masukan->refresh()->status, 'PJO tak menghabiskan sorotan milik SH');

        $sh = User::where('nrp', 'SH-0001')->firstOrFail();     // sedepartemen
        $this->actingAs($sh)->get(route('documents.show', $doc))->assertOk();
        $this->assertSame('dibaca', $masukan->refresh()->status);
    }

    /** A7 — pengiriman masukan direm supaya lonceng SH/DH tak bisa dibanjiri. */
    public function test_pengiriman_masukan_direm(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl, 'SOP Rem Masukan');

        for ($i = 1; $i <= 10; $i++) {
            $this->actingAs($nonStaff)
                ->post(route('documents.feedback.store', $doc), ['isi' => "Masukan ke-{$i}."])
                ->assertRedirect();
        }

        $this->actingAs($nonStaff)
            ->post(route('documents.feedback.store', $doc), ['isi' => 'Yang ke-11.'])
            ->assertStatus(429);

        $this->assertSame(10, DocumentFeedback::where('document_id', $doc->id)->count());
    }

    /**
     * A8 — departemen tanpa SH/DH aktif: masukan tak boleh masuk ke ruang hampa.
     */
    public function test_dept_tanpa_kepala_jatuh_ke_pjo(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        // Seluruh SH/DH departemen itu berhenti aktif ('pending' — enum kolom
        // status hanya mengenal active/pending/rejected).
        User::where('department_id', $gl->department_id)
            ->whereIn('jabatan', [User::JABATAN_SECTION_HEAD, User::JABATAN_DEPARTEMEN_HEAD])
            ->update(['status' => 'pending']);

        $doc = $this->dokumenBerlaku($gl, 'SOP Tanpa Kepala');
        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Ada yang harus tahu.'])
            ->assertRedirect();

        Notification::assertSentTo($pjo, \App\Notifications\DocumentNotification::class);
    }

    /**
     * Kanal masukan HARUS terlihat Non-Staff di web (permintaan 1 Agustus 2026:
     * orang lapangan tak selalu memegang HP saat di kantor) — dan tetap
     * tertutup bagi peran lain.
     */
    public function test_kanal_masukan_tampil_bagi_non_staff_di_web(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl, 'SOP Kanal Web');

        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Rambu simpang kurang jelas.']);
        $masukan = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();

        // Halaman Dokumen Berlaku: tombol + modal (memuat riwayat masukannya
        // sendiri), TANPA tombol Ajukan Revisi.
        $this->actingAs($nonStaff)->get(route('documents.published'))
            ->assertOk()
            ->assertSee('Beri Masukan')
            ->assertSee('modalMasukan'.$doc->id)
            ->assertSee($masukan->feedback_number)
            ->assertDontSee('Ajukan Revisi');

        // Halaman detail: panel Masukan Lapangan, tanpa form balasan (itu SH/DH).
        $this->actingAs($nonStaff)->get(route('documents.show', $doc))
            ->assertOk()
            ->assertSee('Masukan Lapangan')
            ->assertSee('Rambu simpang kurang jelas.')
            ->assertDontSee('Balas &amp; Tutup', false);

        // Masukan rekan sedepartemen bukan urusannya — hanya miliknya yang tampil.
        $lain = User::create([
            'name' => 'Non-Staff Lain', 'nrp' => 'STF-9999', 'jabatan' => User::JABATAN_STAFF,
            'status' => 'active', 'password' => bcrypt('rahasia123'), 'department_id' => $gl->department_id,
        ]);
        $this->actingAs($lain)->post(route('documents.feedback.store', $doc), ['isi' => 'Masukan rekan.']);
        $this->actingAs($nonStaff)->get(route('documents.show', $doc))
            ->assertOk()
            ->assertDontSee('Masukan rekan.');

        // GL melihat halaman yang sama TANPA kanal masukan.
        $this->actingAs($gl)->get(route('documents.published'))
            ->assertOk()
            ->assertDontSee('Beri Masukan');
    }

    /**
     * Lencana di "Dokumen Berlaku" menghitung masukan yang BELUM ditindak —
     * sudah dibaca tetap terhitung, yang sudah ditutup tidak.
     */
    public function test_lencana_hanya_menghitung_masukan_yang_belum_ditindak(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $nonStaff = User::where('nrp', 'STF-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $doc = $this->dokumenBerlaku($gl, 'SOP Lencana Masukan');

        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Masukan pertama.']);
        $this->actingAs($nonStaff)->post(route('documents.feedback.store', $doc), ['isi' => 'Masukan kedua.']);

        $this->actingAs($sh)->get(route('documents.published'))->assertSee('2 masukan');

        // Membuka detail hanya menandai "dibaca" — lencana tetap hidup.
        $this->actingAs($sh)->get(route('documents.show', $doc))->assertOk();
        $this->actingAs($sh)->get(route('documents.published'))->assertSee('2 masukan');

        $ditutup = DocumentFeedback::where('document_id', $doc->id)->firstOrFail();
        $this->actingAs($sh)->post(route('documents.feedback.respond', $ditutup), ['balasan' => 'Sudah sesuai.']);
        $this->actingAs($sh)->get(route('documents.published'))->assertSee('1 masukan');
    }
}
