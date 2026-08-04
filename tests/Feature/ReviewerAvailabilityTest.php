<?php

namespace Tests\Feature;

use App\Models\Document;
use App\Models\DocumentType;
use App\Models\User;
use App\Models\UserOffDay;
use App\Services\DocumentService;
use App\Services\ReviewerAvailability;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

/**
 * Ketersediaan peninjau: cuti/off day + batas beban dokumen (FITUR-BARU-v4 §6).
 *
 * Yang dikunci di sini adalah JANJI fiturnya: peninjau yang penuh atau sedang
 * off tak bisa DITUGASI dokumen baru — di layar MAUPUN di server — sementara
 * dokumen yang sudah dipegangnya sama sekali tidak terganggu.
 */
class ReviewerAvailabilityTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();

        // API libur nasional tak pernah dipanggil sungguhan dari test: suite
        // harus jalan tanpa internet dan tak boleh bergantung pada layanan luar.
        Http::preventStrayRequests();
        Http::fake(['api-harilibur.vercel.app/*' => Http::response([], 200)]);
        cache()->forget('libur_nasional:'.now()->year);
    }

    private function draft(User $gl, string $judul): Document
    {
        $type = DocumentType::where('code', 'SOP')->firstOrFail();
        $doc = app(DocumentService::class)->createDraft($gl, $type, $gl->department, $judul);
        $doc->update(['current_step' => 2]);

        return $doc->refresh();
    }

    /** Dokumen yang MEMBEBANI seorang peninjau: sudah dikirim, belum lepas. */
    private function bebani(User $gl, User $sh, int $jumlah): void
    {
        for ($i = 1; $i <= $jumlah; $i++) {
            $this->draft($gl, "SOP Beban {$i}")
                ->update(['reviewer_id' => $sh->id, 'status' => 'waiting_for_review']);
        }
    }

    public function test_peninjau_penuh_tak_bisa_dipilih_di_layar_maupun_di_server(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        $this->bebani($gl, $sh, 2);   // batas bawaan = 2
        $doc = $this->draft($gl, 'SOP Uji Batas');

        $ketersediaan = app(ReviewerAvailability::class)->untuk(collect([$sh]), $doc)[$sh->id];
        $this->assertSame(2, $ketersediaan['beban']);
        $this->assertTrue($ketersediaan['penuh']);
        $this->assertFalse($ketersediaan['tersedia']);

        // Layar: barisnya terkunci.
        $this->actingAs($gl)->get(route('documents.edit', ['document' => $doc, 'view_step' => 2]))
            ->assertOk()
            ->assertSee('Penuh — 2 dokumen berjalan');

        // Server: dipaksakan lewat POST pun ditolak, dan pilihannya tak tersimpan.
        $this->actingAs($gl)->post(route('documents.saveStep', $doc), [
            'step' => 2, 'action' => 'next',
            'sections' => ['peninjau' => $sh->id, 'penyetuju' => $pjo->id],
        ])->assertRedirect();

        $this->assertNull($doc->refresh()->reviewer_id, 'peninjau penuh tak boleh tersimpan');
    }

    /** Dokumen yang SEDANG disunting tak boleh ikut dihitung sebagai beban. */
    public function test_dokumen_yang_sedang_disunting_tak_dihitung_sebagai_beban(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();

        $this->bebani($gl, $sh, 1);
        $doc = $this->draft($gl, 'SOP Sedang Disunting');
        $doc->update(['reviewer_id' => $sh->id, 'status' => 'waiting_for_review']);

        $avail = app(ReviewerAvailability::class);

        $this->assertSame(2, $avail->untuk(collect([$sh]))[$sh->id]['beban'], 'tanpa pengecualian: 2');
        $this->assertSame(1, $avail->untuk(collect([$sh]), $doc)[$sh->id]['beban'], 'dokumen ini tak ikut dihitung');
        $this->assertTrue($avail->untuk(collect([$sh]), $doc)[$sh->id]['tersedia'], 'jadi masih bisa dipilih ulang');
    }

    public function test_peninjau_yang_off_tak_bisa_ditugasi_dan_kembali_di_hari_kerja(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        UserOffDay::create([
            'user_id' => $sh->id, 'jenis' => 'cuti',
            'mulai' => now()->toDateString(), 'sampai' => now()->addDays(2)->toDateString(),
        ]);

        $doc = $this->draft($gl, 'SOP Uji Off');
        $ketersediaan = app(ReviewerAvailability::class)->untuk(collect([$sh]), $doc)[$sh->id];

        $this->assertTrue($ketersediaan['off']);
        $this->assertFalse($ketersediaan['tersedia']);
        $this->assertSame(0, $ketersediaan['beban'], 'off bukan beban — dua sebab yang berbeda');

        // "Kembali Sabtu" tak berguna bagi siapa pun: yang dicari GL adalah hari
        // KERJA pertama saat orangnya benar-benar bisa menerima dokumen lagi.
        $kembali = $ketersediaan['kembali'];
        $this->assertTrue($kembali->greaterThan(now()->addDays(2)));
        $this->assertFalse($kembali->isWeekend(), 'hari kembali tak boleh jatuh di akhir pekan');

        $this->actingAs($gl)->post(route('documents.saveStep', $doc), [
            'step' => 2, 'action' => 'next',
            'sections' => ['peninjau' => $sh->id, 'penyetuju' => $pjo->id],
        ])->assertRedirect();

        $this->assertNull($doc->refresh()->reviewer_id, 'peninjau yang off tak boleh tersimpan');
    }

    /**
     * Off menghalangi PENUGASAN BARU saja — dokumen yang sudah dipegang tetap
     * di tangannya, dan pembuatnya diberi tahu (ketetapan pemilik).
     */
    public function test_off_tak_menarik_dokumen_yang_sudah_dipegang(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        $doc = $this->draft($gl, 'SOP Sudah Ditugaskan');
        $doc->update(['reviewer_id' => $sh->id, 'approver_id' => $pjo->id]);

        // SH mengajukan off SESUDAH ditunjuk.
        $this->actingAs($sh)->post(route('off.store'), [
            'jenis' => 'cuti',
            'mulai' => now()->toDateString(),
            'sampai' => now()->addDay()->toDateString(),
        ])->assertRedirect()->assertSessionHasNoErrors();

        $doc->refresh();
        $this->assertSame($sh->id, $doc->reviewer_id, 'dokumen TIDAK berpindah tangan');

        // Kirim tetap lolos: memeriksa ulang di sini hanya akan membuat dokumen
        // yang sah mendadak gagal dikirim dengan pesan yang membingungkan.
        $this->actingAs($gl)->post(route('documents.saveStep', $doc), [
            'step' => 2, 'action' => 'submit',
            'sections' => ['peninjau' => $sh->id, 'penyetuju' => $pjo->id],
        ])->assertRedirect();

        $this->assertSame('waiting_for_review', $doc->refresh()->status);
    }

    public function test_pembuat_diberi_tahu_saat_peninjaunya_off(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();

        $this->draft($gl, 'SOP Peninjau Off')
            ->update(['reviewer_id' => $sh->id, 'status' => 'in_review']);

        $this->actingAs($sh)->post(route('off.store'), [
            'jenis' => 'off_day',
            'mulai' => now()->toDateString(),
            'sampai' => now()->addDay()->toDateString(),
        ])->assertRedirect();

        Notification::assertSentTo($gl, \App\Notifications\DocumentNotification::class);
    }

    public function test_pengajuan_off_menolak_rentang_terbalik_dan_bertindih(): void
    {
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();

        // Selesai sebelum mulai.
        $this->actingAs($sh)->post(route('off.store'), [
            'jenis' => 'cuti',
            'mulai' => now()->addDays(5)->toDateString(),
            'sampai' => now()->addDays(2)->toDateString(),
        ])->assertSessionHasErrors('sampai');

        $this->actingAs($sh)->post(route('off.store'), [
            'jenis' => 'cuti',
            'mulai' => now()->addDays(2)->toDateString(),
            'sampai' => now()->addDays(5)->toDateString(),
        ])->assertSessionHasNoErrors();

        // Bertindih dengan yang barusan.
        $this->actingAs($sh)->post(route('off.store'), [
            'jenis' => 'dinas_luar',
            'mulai' => now()->addDays(4)->toDateString(),
            'sampai' => now()->addDays(6)->toDateString(),
        ])->assertSessionHasErrors('mulai');

        $this->assertSame(1, $sh->offDays()->count(), 'hanya satu yang tersimpan');
    }

    public function test_off_hanya_bisa_dibatalkan_pemiliknya(): void
    {
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $dh = User::where('nrp', 'DH-0001')->firstOrFail();

        $off = UserOffDay::create([
            'user_id' => $sh->id, 'jenis' => 'cuti',
            'mulai' => now()->addDay()->toDateString(), 'sampai' => now()->addDays(2)->toDateString(),
        ]);

        $this->actingAs($dh)->delete(route('off.destroy', $off))->assertForbidden();
        $this->assertDatabaseHas('user_off_days', ['id' => $off->id]);

        $this->actingAs($sh)->delete(route('off.destroy', $off))->assertRedirect();
        $this->assertDatabaseMissing('user_off_days', ['id' => $off->id]);
    }

    /** Knob config benar-benar berfungsi: 0 = tanpa batas. */
    public function test_batas_nol_berarti_tanpa_batas(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();

        $this->bebani($gl, $sh, 3);
        config(['smartpro.peninjau.batas_dokumen' => 0]);

        $ketersediaan = app(ReviewerAvailability::class)->untuk(collect([$sh]))[$sh->id];
        $this->assertSame(3, $ketersediaan['beban']);
        $this->assertFalse($ketersediaan['penuh'], 'batas 0 = tak pernah penuh');
        $this->assertTrue($ketersediaan['tersedia']);
    }

    /**
     * API libur nasional mati → pita tetap terbentuk dan akhir pekan tetap
     * ditandai. Libur hanyalah hiasan pita; ia tak pernah memblokir siapa pun.
     */
    public function test_pita_tetap_utuh_walau_api_libur_gagal(): void
    {
        Http::fake(['api-harilibur.vercel.app/*' => Http::response('gagal', 500)]);
        cache()->forget('libur_nasional:'.now()->year);

        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $pita = app(ReviewerAvailability::class)->untuk(collect([$sh]))[$sh->id]['pita'];

        $this->assertCount(config('smartpro.peninjau.hari_pita'), $pita);
        $this->assertSame(now()->toDateString(), $pita[0]['tanggal']->toDateString(), 'sel pertama = hari ini');

        foreach ($pita as $sel) {
            if ($sel['tanggal']->isWeekend()) {
                $this->assertSame(ReviewerAvailability::SEL_TUTUP, $sel['status'], 'akhir pekan dihitung lokal, bukan dari API');
            }
        }
    }

    /**
     * Batas 2 dokumen TIDAK berlaku bagi penyetuju: PJO hanya satu orang, dan
     * memblokirnya berarti seluruh SOP di 7 departemen berhenti bisa dikirim.
     */
    public function test_penyetuju_tak_pernah_terkunci(): void
    {
        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        UserOffDay::create([
            'user_id' => $pjo->id, 'jenis' => 'cuti',
            'mulai' => now()->toDateString(), 'sampai' => now()->addDays(3)->toDateString(),
        ]);

        $doc = $this->draft($gl, 'SOP Penyetuju Off');

        $this->actingAs($gl)->post(route('documents.saveStep', $doc), [
            'step' => 2, 'action' => 'next',
            'sections' => ['penyetuju' => $pjo->id],
        ])->assertRedirect();

        $this->assertSame($pjo->id, $doc->refresh()->approver_id, 'penyetuju yang off tetap boleh dipilih');
    }

    /**
     * Bagian KEDUA fitur §6: pembuat tambahan ikut menerima dokumen revisinya.
     *
     * Sebelumnya namanya tercantum di halaman pengesahan tapi ia tak pernah
     * menerima apa pun — dokumen yang ikut ia susun tak muncul di menu mana pun
     * miliknya.
     */
    public function test_pembuat_tambahan_ikut_menerima_dokumen_revisi(): void
    {
        Notification::fake();

        $gl = User::where('nrp', 'GL-0001')->firstOrFail();
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        // Kandidat pembuat tambahan: GL/Non-Staff sedepartemen (CLAUDE.md §6).
        $rekan = User::where('nrp', 'GLICT-0002')->firstOrFail();

        $doc = $this->draft($gl, 'SOP Dengan Pembuat Tambahan');
        $doc->authors()->create(['user_id' => $rekan->id, 'is_primary' => false]);
        $doc->update(['status' => 'published', 'published_at' => now()]);

        $this->actingAs($sh)->post(route('documents.requestRevision', $doc), [
            'alasan' => 'Menyesuaikan prosedur terbaru.',
        ])->assertRedirect();

        $revisi = Document::where('doc_number', $doc->doc_number)->where('id', '!=', $doc->id)->firstOrFail();

        $this->assertTrue(
            $revisi->authors()->where('user_id', $rekan->id)->where('is_primary', false)->exists(),
            'pembuat tambahan ikut terbawa ke draft revisinya',
        );

        Notification::assertSentTo($rekan, \App\Notifications\DocumentNotification::class);

        // Dan dokumennya muncul di menu "Dokumen Saya" miliknya.
        $this->actingAs($rekan)->get(route('documents.index'))
            ->assertOk()
            ->assertSee('SOP Dengan Pembuat Tambahan');
    }

    /** Kartu "Ketersediaan Saya" tampil bagi peran yang ikut alur. */
    public function test_kartu_ketersediaan_tampil_di_dashboard(): void
    {
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();

        $this->actingAs($sh)->get(route('dashboard'))
            ->assertOk()
            ->assertSee('Ketersediaan Saya')
            ->assertSee('Ajukan Off');

        UserOffDay::create([
            'user_id' => $sh->id, 'jenis' => 'cuti',
            'mulai' => now()->toDateString(), 'sampai' => now()->addDays(2)->toDateString(),
        ]);

        $this->actingAs($sh)->get(route('dashboard'))
            ->assertOk()
            ->assertSee('Cuti — kembali');
    }

    /**
     * Akhir pekan TAK DIBEDAKAN sama sekali dari hari kerja.
     *
     * Ketetapan pemilik (4 Agustus 2026). Dua percobaan sebelumnya sama-sama
     * ditolak: hari tutup dibiarkan tanpa batang (barisnya jadi berlubang), lalu
     * batangnya diredupkan (masih terbaca sebagai "ada apa-apanya"). Yang
     * dibedakan pita ini cuma SATU hal — orangnya ada atau tidak.
     *
     * Sisi logikanya tak ikut berubah: hari tutup tetap dilewati saat menghitung
     * "kembali tanggal berapa", dan itu dijaga test lain di berkas ini.
     */
    public function test_akhir_pekan_tampil_sama_dengan_hari_kerja(): void
    {
        $sh = User::where('nrp', 'SH-0001')->firstOrFail();
        $panjang = (int) config('smartpro.peninjau.hari_pita', 14);

        $html = $this->actingAs($sh)->get(route('dashboard'))->assertOk()->getContent();

        // Dihitung dari MARKUP-nya (`class="pp-kal-tanda pp-av-…"`), bukan dari
        // nama kelasnya: definisi CSS `.pp-kal-tanda` ikut terkirim ke peramban
        // dan akan terhitung sebagai satu strip hantu.
        $this->assertSame(
            $panjang,
            substr_count($html, 'class="pp-kal-tanda pp-av-'),
            "kalender {$panjang} hari harus punya {$panjang} strip — tak satu pun hari dilewati"
        );

        // Jendela 14 hari SELALU memuat akhir pekan, jadi kasusnya pasti tersentuh.
        $this->assertStringContainsString('pp-kal-tanda pp-av-tutup', $html, 'hari tutup tetap berstrip');

        // Dan selnya tak lagi membawa penanda pembeda apa pun.
        $this->assertStringNotContainsString('is-tutup', $html, 'hari tutup tak diberi kelas pembeda');
    }
}
