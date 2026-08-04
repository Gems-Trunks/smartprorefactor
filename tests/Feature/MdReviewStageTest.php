<?php

namespace Tests\Feature;

use App\Models\Document;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

/**
 * Tahap Management Development — peninjau KEDUA (sistematika penulisan).
 *
 * Yang dikunci di sini adalah bahaya utamanya: **dokumen lolos ke PJO tanpa
 * melewati MD**. Kalau itu terjadi tanpa test, tak seorang pun akan sadar —
 * dokumen tetap terbit, hanya saja satu tahap mutu diam-diam terlewat.
 */
class MdReviewStageTest extends TestCase
{
    use DatabaseTransactions;

    public function test_konfigurasi_menetapkan_sop_lewat_md_dan_jenis_lain_tidak(): void
    {
        $this->assertSame(['SOP'], config('smartpro.md.jenis_wajib'));
    }

    public function test_sop_wajib_lewat_md_ik_sp_jsa_tidak(): void
    {
        foreach (['SOP' => true, 'IK' => false, 'SP' => false, 'JSA' => false] as $kode => $harus) {
            $dok = Document::whereHas('type', fn ($q) => $q->where('code', $kode))->first();

            $this->assertNotNull($dok, "Data uji jenis {$kode} tidak ditemukan.");
            $this->assertSame(
                $harus,
                $dok->perluTinjauanMd(),
                "Jenis {$kode} salah dinilai soal keharusan melewati MD."
            );
        }
    }

    public function test_akun_md_ada_dan_izinnya_tepat(): void
    {
        $md = User::peninjauMd()->get();

        $this->assertNotEmpty($md, 'Tak ada akun MD — dokumen SOP akan tersangkut di verifikasi_md.');

        foreach ($md as $u) {
            $this->assertTrue($u->can('document.review_md'));

            // MD MENJEMBATANI ke PJO, bukan menyetujui. Kalau ia punya izin
            // approve, ia bisa mengesahkan dokumen sendiri dan melangkahi PJO.
            $this->assertFalse($u->can('document.approve'), 'MD tidak boleh punya izin menyetujui.');

            // MD bukan peninjau tahap pertama; ia tak boleh masuk antrean SH/DH.
            $this->assertFalse($u->can('document.review'), 'MD tidak boleh punya izin peninjauan tahap pertama.');

            // MD tidak menyusun dokumen.
            $this->assertFalse($u->can('document.create'), 'MD tidak boleh membuat dokumen.');
        }
    }

    public function test_peninjau_tahap_pertama_tidak_kebagian_izin_md(): void
    {
        foreach (['SH-0001', 'DH-0001', 'GL-0001', 'PJO-0001', 'STF-0001'] as $nrp) {
            $u = User::where('nrp', $nrp)->first();
            $this->assertNotNull($u, "Akun uji {$nrp} tidak ada.");
            $this->assertFalse(
                $u->can('document.review_md'),
                "{$nrp} seharusnya TIDAK punya izin peninjauan MD."
            );
        }
    }

    /** Dokumen yang sedang berada di tahap MD; dikembalikan status semulanya oleh transaksi test. */
    private function dokumenDiTahapMd(): Document
    {
        $dok = Document::whereHas('type', fn ($q) => $q->where('code', 'SOP'))->firstOrFail();
        $dok->update(['status' => 'verifikasi_md']);

        return $dok;
    }

    public function test_halaman_tinjau_md_memakai_tampilan_yang_sama_dengan_sh(): void
    {
        $res = $this->actingAs(User::peninjauMd()->firstOrFail())
            ->get(route('review.md.show', $this->dokumenDiTahapMd()));

        $res->assertOk()
            ->assertSee('name="annotations[', false)   // kotak catatan per-bagian
            ->assertSee('Loloskan ke PJO')
            ->assertSee('Kembalikan untuk Perbaikan');
    }

    public function test_panel_ai_hilang_saat_admin_mematikannya(): void
    {
        $md = User::peninjauMd()->firstOrFail();
        $dok = $this->dokumenDiTahapMd();

        // Menyala → panel tampil.
        $md->update(['ai_review_enabled' => true]);
        $this->actingAs($md)->get(route('review.md.show', $dok))
            ->assertOk()->assertSee('AI Review Assist');

        // Dimatikan → panel HILANG, tapi kotak catatan & tombol keputusan tetap.
        $md->update(['ai_review_enabled' => false]);
        $this->actingAs($md)->get(route('review.md.show', $dok))
            ->assertOk()
            ->assertDontSee('AI Review Assist')
            ->assertSee('name="annotations[', false)
            ->assertSee('Loloskan ke PJO');
    }

    public function test_endpoint_ai_md_ditolak_saat_saklarnya_mati(): void
    {
        $md = User::peninjauMd()->firstOrFail();
        $dok = $this->dokumenDiTahapMd();

        // Menyembunyikan tombol BUKAN pengamanan — alamatnya tetap bisa
        // dipanggil langsung, jadi penjagaannya harus ada di server.
        $md->update(['ai_review_enabled' => false]);
        $this->actingAs($md)->post(route('review.md.ai', $dok))->assertForbidden();
    }

    public function test_halaman_tinjau_sh_tetap_menampilkan_panel_ai(): void
    {
        // Penyatuan view tak boleh mengubah perilaku tahap pertama.
        $dok = Document::whereHas('type', fn ($q) => $q->where('code', 'SOP'))->firstOrFail();
        $dok->update(['status' => 'in_review', 'reviewer_id' => User::where('nrp', 'SH-0001')->value('id')]);

        $this->actingAs(User::where('nrp', 'SH-0001')->firstOrFail())
            ->get(route('review.show', $dok))
            ->assertOk()
            ->assertSee('AI Review Assist')
            ->assertSee('Loloskan');
    }

    public function test_pjo_tidak_melihat_dokumen_yang_masih_di_md(): void
    {
        $pjo = User::where('nrp', 'PJO-0001')->first();
        $dok = Document::whereHas('type', fn ($q) => $q->where('code', 'SOP'))->first();

        $asli = $dok->status;
        $dok->update(['status' => 'verifikasi_md']);

        // Halaman persetujuan PJO hanya memuat status `pending_approval`;
        // dokumen yang masih di MD tak boleh bocor ke sana.
        $res = $this->actingAs($pjo)->get(route('approvals.index'));
        $res->assertOk();
        $res->assertDontSee($dok->doc_number);

        $dok->update(['status' => $asli]);
    }
}
