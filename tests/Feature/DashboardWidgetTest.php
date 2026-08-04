<?php

namespace Tests\Feature;

use App\Models\Department;
use App\Models\Document;
use App\Models\DocumentFeedback;
use App\Models\DocumentType;
use App\Models\User;
use App\Services\DocumentService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

/**
 * Dua widget kolom kanan dashboard: "Menunggu di Meja" dan kartu masukan.
 *
 * Yang dikunci di sini adalah LINGKUPNYA — siapa melihat apa. Bentuk visualnya
 * (rel bersegmen, kutipan) sengaja tak diuji: itu berubah tiap kali tampilan
 * dirapikan, dan mengujinya hanya membuat test rapuh tanpa menjaga apa pun.
 */
class DashboardWidgetTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();

        // Kartu Ketersediaan Saya ikut dirender di halaman yang sama, dan ia
        // memanggil API libur nasional. Suite harus jalan tanpa internet.
        Http::preventStrayRequests();
        Http::fake(['api-harilibur.vercel.app/*' => Http::response([], 200)]);
        cache()->forget('libur_nasional:'.now()->year);
    }

    private function makeUser(string $jabatan, Department $dept, string $nama): User
    {
        static $n = 0;
        $n++;
        $u = User::create([
            'name' => $nama, 'nrp' => "DW-{$n}", 'jabatan' => $jabatan,
            'department_id' => $dept->id, 'password' => bcrypt('x'), 'status' => 'active',
        ]);
        $u->assignRole($jabatan);

        return $u;
    }

    /** Dokumen yang sudah dikirim dan sedang menunggu peninjau. */
    private function kirimkan(User $gl, Department $dept, string $judul, ?User $peninjau = null): Document
    {
        $doc = app(DocumentService::class)->createDraft(
            $gl, DocumentType::where('code', 'SOP')->firstOrFail(), $dept, $judul
        );
        $doc->update([
            'status' => 'waiting_for_review',
            'submitted_at' => now()->subDays(5),
            'reviewer_id' => $peninjau?->id,
        ]);

        return $doc->refresh();
    }

    /**
     * Id dokumen yang masuk kartu "Menunggu di Meja" milik seseorang.
     *
     * Dibaca dari data view, BUKAN dari HTML: Log Aktivitas di kolom yang sama
     * ikut memuat nomor dokumen sedepartemen, sehingga memeriksa seluruh HTML
     * akan salah menuduh kartu ini bocor.
     *
     * @return array<int, int>
     */
    private function idDiMeja(User $user): array
    {
        $response = $this->actingAs($user)->get(route('dashboard'))->assertOk();

        return collect($response->viewData('menungguDiMeja'))
            ->pluck('dokumen.id')->all();
    }

    /**
     * Kartu GL memuat dokumennya sendiri dan TIDAK memuat dokumen GL lain
     * sedepartemen — lingkupnya sama dengan menu "Dokumen Saya".
     */
    public function test_kartu_meja_gl_hanya_memuat_dokumennya_sendiri(): void
    {
        $dept = Department::where('code', 'ICTMD')->firstOrFail();
        $saya = $this->makeUser('group_leader', $dept, 'GL Saya');
        $lain = $this->makeUser('group_leader', $dept, 'GL Lain');

        $milikSaya = $this->kirimkan($saya, $dept, 'SOP Punya Saya');
        $milikLain = $this->kirimkan($lain, $dept, 'SOP Punya Orang Lain');

        $ids = $this->idDiMeja($saya);

        $this->assertContains($milikSaya->id, $ids, 'dokumen buatannya sendiri muncul');
        $this->assertNotContains($milikLain->id, $ids, 'dokumen GL lain sedepartemen TIDAK muncul');
    }

    /** Dokumen yang ia bantu susun ikut muncul — sama seperti di "Dokumen Saya". */
    public function test_kartu_meja_gl_memuat_dokumen_yang_ia_bantu_susun(): void
    {
        $dept = Department::where('code', 'ICTMD')->firstOrFail();
        $pembuat = $this->makeUser('group_leader', $dept, 'GL Pembuat');
        $pembantu = $this->makeUser('group_leader', $dept, 'GL Pembantu');

        $doc = $this->kirimkan($pembuat, $dept, 'SOP Disusun Berdua');
        $doc->authors()->create(['user_id' => $pembantu->id, 'is_primary' => false]);

        $this->assertContains($doc->id, $this->idDiMeja($pembantu));
    }

    /** SH melihat SELURUH dokumen berjalan di departemennya, dan hanya itu. */
    public function test_kartu_meja_sh_melihat_sedepartemen(): void
    {
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();

        $sh = $this->makeUser('section_head', $ictmd, 'SH ICTMD');
        $glSedept = $this->makeUser('group_leader', $ictmd, 'GL Sedept');
        $glDeptLain = $this->makeUser('group_leader', $she, 'GL Dept Lain');

        $sedept = $this->kirimkan($glSedept, $ictmd, 'SOP Sedepartemen', $sh);
        $deptLain = $this->kirimkan($glDeptLain, $she, 'SOP Departemen Lain');

        $ids = $this->idDiMeja($sh);

        $this->assertContains($sedept->id, $ids);
        $this->assertNotContains($deptLain->id, $ids);
    }

    /**
     * Umur menghangat sendiri: ≤2 hari netral, 3–6 `--su-warn`, ≥7 `--su-danger`.
     *
     * Inilah satu-satunya hal dari kartu ini yang benar-benar dibaca sekilas,
     * jadi ambang batasnya dikunci — bukan bentuk relnya.
     */
    public function test_umur_dokumen_diwarnai_menurut_ambangnya(): void
    {
        $dept = Department::where('code', 'ICTMD')->firstOrFail();
        $gl = $this->makeUser('group_leader', $dept, 'GL Umur');

        foreach ([1, 5, 9] as $hari) {
            $this->kirimkan($gl, $dept, "SOP Umur {$hari}")
                ->update(['submitted_at' => now()->subDays($hari)]);
        }

        $html = $this->actingAs($gl)->get(route('dashboard'))->assertOk()->getContent();

        // Satu baris tiap ambang: netral (tanpa kelas), is-sedang, is-lama.
        $this->assertStringContainsString('<span class="pp-umur">1 hari</span>', $html);
        $this->assertStringContainsString('<span class="pp-umur is-sedang">5 hari</span>', $html);
        $this->assertStringContainsString('<span class="pp-umur is-lama">9 hari</span>', $html);
    }

    /** Masukan terbit sebagai dokumen Berlaku di sebuah departemen. */
    private function masukan(User $pengirim, Department $dept, string $isi): DocumentFeedback
    {
        $gl = $this->makeUser('group_leader', $dept, 'GL Penulis '.$dept->code);
        $doc = app(DocumentService::class)->createDraft(
            $gl, DocumentType::where('code', 'SOP')->firstOrFail(), $dept, 'SOP Berlaku '.$dept->code
        );
        $doc->update(['status' => 'published', 'published_at' => now()]);

        return DocumentFeedback::create([
            'feedback_number' => 'MSK-TEST-'.$doc->id,
            'document_id' => $doc->id,
            'user_id' => $pengirim->id,
            'isi' => $isi,
            'status' => 'baru',
        ]);
    }

    /** Widget SH hanya memuat masukan departemennya sendiri. */
    public function test_widget_masukan_sh_hanya_departemennya(): void
    {
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();

        $sh = $this->makeUser('section_head', $ictmd, 'SH Penindak');
        $staffSedept = $this->makeUser('staff', $ictmd, 'Non-Staff Sedept');
        $staffDeptLain = $this->makeUser('staff', $she, 'Non-Staff Dept Lain');

        $this->masukan($staffSedept, $ictmd, 'Rambu di simpang tiga sudah pudar');
        $this->masukan($staffDeptLain, $she, 'Masukan dari departemen sebelah');

        $this->actingAs($sh)->get(route('dashboard'))
            ->assertOk()
            ->assertSee('Masukan Lapangan')
            ->assertSee('Rambu di simpang tiga sudah pudar')
            ->assertDontSee('Masukan dari departemen sebelah');
    }

    /** Non-Staff melihat kirimannya sendiri BESERTA balasan — pertama kali di web. */
    public function test_widget_masukan_non_staff_melihat_kiriman_dan_balasan(): void
    {
        $dept = Department::where('code', 'ICTMD')->firstOrFail();
        $saya = $this->makeUser('staff', $dept, 'Non-Staff Saya');
        $oranglain = $this->makeUser('staff', $dept, 'Non-Staff Lain');

        $milikSaya = $this->masukan($saya, $dept, 'Tangga akses belum berpegangan');
        $milikSaya->update([
            'status' => 'ditolak',
            'balasan' => 'Sudah dijadwalkan perbaikan minggu depan.',
            'replied_at' => now(),
        ]);
        $this->masukan($oranglain, $dept, 'Kiriman milik orang lain');

        $this->actingAs($saya)->get(route('dashboard'))
            ->assertOk()
            ->assertSee('Masukan Saya')
            ->assertSee('Tangga akses belum berpegangan')
            ->assertSee('Sudah dijadwalkan perbaikan minggu depan.')
            ->assertDontSee('Kiriman milik orang lain');
    }

    /** Non-Staff tak pernah punya dokumen "di meja", jadi kartunya tak dirender. */
    public function test_non_staff_tak_mendapat_kartu_meja(): void
    {
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $staff = $this->makeUser('staff', $ictmd, 'Non-Staff Tanpa Meja');
        $gl = $this->makeUser('group_leader', $ictmd, 'GL Sedept Non-Staff');
        $this->kirimkan($gl, $ictmd, 'SOP Sedang Berjalan');

        $response = $this->actingAs($staff)->get(route('dashboard'))->assertOk();

        $this->assertEmpty($response->viewData('menungguDiMeja'), 'Non-Staff tak punya dokumen di meja siapa pun');
        // Judul kartunya juga tak boleh dirender. Dicari lewat markup <h6>-nya,
        // bukan teks polos: komentar CSS di dashboard menyebut nama kartu ini
        // dan ikut terkirim ke peramban.
        $response->assertDontSee('<h6 class="fw-bold mb-0">Menunggu di Meja</h6>', false);
    }
}
