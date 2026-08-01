<?php

namespace Tests\Feature;

use App\Models\Department;
use App\Models\Document;
use App\Models\DocumentType;
use App\Models\User;
use App\Services\DocumentService;
use App\Services\DocumentWizard;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

/**
 * Pembuat tambahan (v3 rev): hanya **GL & Non-Staff dari departemen yang SAMA**
 * dengan dokumen. SH/DH/PJO dikecualikan karena mereka peninjau/penyetuju —
 * tak boleh merangkap penyusun dokumen yang kelak mereka nilai sendiri.
 *
 * Aturannya dipusatkan di DocumentWizard::coAuthorCandidates() dan dipakai
 * BERSAMA oleh dropdown maupun penyimpanan, sehingga tak mungkin berbeda.
 */
class CoAuthorCandidateTest extends TestCase
{
    use DatabaseTransactions;

    private function makeUser(string $jabatan, Department $dept, string $nama): User
    {
        static $n = 0;
        $n++;
        $u = User::create([
            'name' => $nama, 'nrp' => "CA-{$n}", 'jabatan' => $jabatan,
            'department_id' => $dept->id, 'password' => bcrypt('x'), 'status' => 'active',
        ]);
        $u->assignRole($jabatan);

        return $u;
    }

    /** Draft SOP milik GL ICTMD + rombongan kandidat untuk diuji. */
    private function scenario(): array
    {
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();

        $pembuat = $this->makeUser('group_leader', $ictmd, 'Pembuat Utama');
        $doc = app(DocumentService::class)->createDraft(
            $pembuat, DocumentType::where('code', 'SOP')->firstOrFail(), $ictmd, 'SOP Pembuat Tambahan'
        );

        return [$doc, $pembuat, [
            'glSedept' => $this->makeUser('group_leader', $ictmd, 'GL Sedept'),
            'staffSedept' => $this->makeUser('staff', $ictmd, 'Non-Staff Sedept'),
            'shSedept' => $this->makeUser('section_head', $ictmd, 'SH Sedept'),
            'dhSedept' => $this->makeUser('departemen_head', $ictmd, 'DH Sedept'),
            'glDeptLain' => $this->makeUser('group_leader', $she, 'GL Dept Lain'),
            'staffDeptLain' => $this->makeUser('staff', $she, 'Non-Staff Dept Lain'),
        ]];
    }

    /**
     * Daftar kandidat hanya GL & Non-Staff sedepartemen.
     *
     * Diperiksa langsung ke sumbernya, BUKAN lewat HTML halaman: langkah 2
     * memuat beberapa pemilih sekaligus (peninjau/penyetuju), sehingga nama
     * SH/DH memang wajar muncul di sana — memeriksa seluruh HTML akan salah
     * menuduh. Sisi ujung-ke-ujungnya dijaga test penyimpanan di bawah.
     */
    public function test_candidates_are_same_department_gl_and_non_staff_only(): void
    {
        [$doc, $pembuat, $u] = $this->scenario();

        $ids = app(DocumentWizard::class)->coAuthorCandidates($doc)->pluck('id');

        $this->assertTrue($ids->contains($u['glSedept']->id), 'GL sedepartemen jadi kandidat');
        $this->assertTrue($ids->contains($u['staffSedept']->id), 'Non-Staff sedepartemen jadi kandidat');

        $this->assertFalse($ids->contains($u['shSedept']->id), 'SH sedepartemen BUKAN kandidat');
        $this->assertFalse($ids->contains($u['dhSedept']->id), 'DH sedepartemen BUKAN kandidat');
        $this->assertFalse($ids->contains($u['glDeptLain']->id), 'GL departemen lain BUKAN kandidat');
        $this->assertFalse($ids->contains($u['staffDeptLain']->id), 'Non-Staff departemen lain BUKAN kandidat');
        $this->assertFalse($ids->contains($pembuat->id), 'pembuat utama tak jadi kandidat tambahan');
    }

    /** Pemilih "Pembuat Tambahan" tetap tampil di wizard langkah 2. */
    public function test_co_author_picker_is_rendered_on_step_two(): void
    {
        [$doc, $pembuat] = $this->scenario();

        // Untuk draft yang BISA diedit, halaman memakai current_step dokumen
        // (query view_step diabaikan) — jadi majukan dulu ke langkah 2.
        $doc->update(['current_step' => 2]);

        $this->actingAs($pembuat)->get(route('documents.edit', $doc))
            ->assertOk()
            ->assertSee('Pembuat Tambahan')
            ->assertSee('sections[pembuat_tambahan]', false);
    }

    /**
     * Pertahanan kedua: kiriman POST berisi id TAK SAH dibuang saat disimpan.
     * Menyaring dropdown saja tidak cukup — id bisa dikirim langsung.
     */
    public function test_ineligible_ids_are_rejected_on_save(): void
    {
        [$doc, $pembuat, $u] = $this->scenario();

        $this->actingAs($pembuat)->post(route('documents.saveStep', $doc), [
            'step' => 2,
            'action' => 'save',
            'sections' => ['pembuat_tambahan' => [
                $u['glSedept']->id,        // sah
                $u['staffSedept']->id,     // sah
                $u['shSedept']->id,        // TIDAK sah — peninjau
                $u['dhSedept']->id,        // TIDAK sah — peninjau
                $u['glDeptLain']->id,      // TIDAK sah — departemen lain
                $u['staffDeptLain']->id,   // TIDAK sah — departemen lain
                $pembuat->id,              // TIDAK sah — pembuat utama
            ]],
        ])->assertRedirect();

        $tersimpan = Document::find($doc->id)->authors()->where('is_primary', false)
            ->pluck('user_id')->sort()->values()->all();

        $this->assertSame(
            collect([$u['glSedept']->id, $u['staffSedept']->id])->sort()->values()->all(),
            $tersimpan,
            'hanya GL & Non-Staff sedepartemen yang tersimpan'
        );
    }
}
