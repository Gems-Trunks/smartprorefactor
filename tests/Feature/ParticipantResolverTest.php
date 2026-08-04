<?php

namespace Tests\Feature;

use App\Models\Department;
use App\Models\DocumentType;
use App\Models\User;
use App\Services\DocumentParticipantResolver;
use App\Services\DocumentService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class ParticipantResolverTest extends TestCase
{
    use DatabaseTransactions;

    private function makeUser(string $role, ?Department $dept): User
    {
        static $n = 0;
        $n++;
        $u = User::create([
            'name' => "T {$role} {$n}", 'nrp' => "T-{$role}-{$n}", 'jabatan' => $role,
            'department_id' => $dept?->id, 'password' => bcrypt('x'), 'status' => 'active',
        ]);
        $u->assignRole($role);

        return $u;
    }

    public function test_sop_reviewer_own_dept_and_approver_pjo_only(): void
    {
        $resolver = app(DocumentParticipantResolver::class);
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();
        $type = DocumentType::where('code', 'SOP')->firstOrFail();

        $gl = $this->makeUser('group_leader', $ictmd);
        $shIct = $this->makeUser('section_head', $ictmd);
        $shShe = $this->makeUser('section_head', $she);

        $doc = app(DocumentService::class)->createDraft($gl, $type, $ictmd, 'SOP Matriks');

        $reviewers = $resolver->reviewerCandidates($doc)->pluck('id');
        $this->assertTrue($reviewers->contains($shIct->id), 'SH dept sendiri jadi peninjau SOP');
        $this->assertFalse($reviewers->contains($shShe->id), 'SH dept lain BUKAN peninjau SOP');

        // Approver SOP = PJO saja (SH dept tidak boleh)
        $this->assertFalse($resolver->approverCandidates($doc)->pluck('id')->contains($shIct->id));
        $this->assertTrue($resolver->approverCandidates($doc)->every(fn ($u) => $u->hasRole('pimpinan')));
    }

    /**
     * v3 rev — JSA dari dept SELAIN SHE/Plant ditinjau GROUP LEADER SHE & Plant
     * (peninjauan K3 berbasis kompetensi, bukan hierarki). SH/DH dept pembuat
     * TIDAK meninjau; mereka yang MENYETUJUI (lihat test penyetuju).
     */
    public function test_jsa_other_dept_is_reviewed_by_she_plant_group_leaders(): void
    {
        $resolver = app(DocumentParticipantResolver::class);
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();
        $plant = Department::where('code', 'PLANT')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $gl = $this->makeUser('group_leader', $ictmd);
        $dhIct = $this->makeUser('departemen_head', $ictmd);
        $shShe = $this->makeUser('section_head', $she);
        $glShe = $this->makeUser('group_leader', $she);
        $glPlant = $this->makeUser('group_leader', $plant);

        $doc = app(DocumentService::class)->createDraft($gl, $type, $ictmd, 'JSA Matriks');
        $reviewers = $resolver->reviewerCandidates($doc)->pluck('id');

        $this->assertTrue($reviewers->contains($glShe->id), 'GL SHE meninjau JSA dept lain');
        $this->assertTrue($reviewers->contains($glPlant->id), 'GL Plant meninjau JSA dept lain');
        $this->assertFalse($reviewers->contains($dhIct->id), 'DH dept pembuat BUKAN peninjau (dia penyetuju)');
        $this->assertFalse($reviewers->contains($shShe->id), 'SH SHE bukan peninjau utk JSA dept lain');
        $this->assertFalse($reviewers->contains($gl->id), 'pembuat tak bisa meninjau dokumennya sendiri');
    }

    /**
     * PJO tak pernah jadi PENINJAU. PJO = penyetuju SOP & JSA; tapi IK & SP disetujui
     * SH/DH dept sendiri SAJA (satu orang meninjau sekaligus menyetujui — PJO tak
     * terlibat), referensi PPA-ADRO-SP/IK.
     */
    public function test_pjo_approver_for_sop_jsa_but_ik_sp_use_dept_heads(): void
    {
        $resolver = app(DocumentParticipantResolver::class);
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $gl = $this->makeUser('group_leader', $ictmd);
        $shIct = $this->makeUser('section_head', $ictmd);
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        // PJO tak pernah jadi peninjau untuk jenis apa pun.
        foreach (['SOP', 'IK', 'SP', 'JSA'] as $code) {
            $doc = app(DocumentService::class)->createDraft($gl, DocumentType::where('code', $code)->firstOrFail(), $ictmd, "{$code} PJO");
            $this->assertFalse($resolver->reviewerCandidates($doc)->pluck('id')->contains($pjo->id), "PJO BUKAN peninjau {$code}");
        }

        // SOP & JSA: PJO adalah penyetuju.
        foreach (['SOP', 'JSA'] as $code) {
            $doc = app(DocumentService::class)->createDraft($gl, DocumentType::where('code', $code)->firstOrFail(), $ictmd, "{$code} approve");
            $this->assertTrue($resolver->approverCandidates($doc)->pluck('id')->contains($pjo->id), "PJO penyetuju {$code}");
        }

        // IK & SP: penyetuju = SH/DH dept sendiri SAJA; PJO tidak.
        foreach (['IK', 'SP'] as $code) {
            $doc = app(DocumentService::class)->createDraft($gl, DocumentType::where('code', $code)->firstOrFail(), $ictmd, "{$code} dual");
            $approvers = $resolver->approverCandidates($doc)->pluck('id');
            $this->assertFalse($approvers->contains($pjo->id), "PJO BUKAN penyetuju {$code}");
            $this->assertTrue($approvers->contains($shIct->id), "SH dept sendiri penyetuju {$code}");
        }
    }

    /**
     * v3 rev — JSA disetujui SH/DH DEPARTEMEN PEMBUAT (atau PJO). Peninjauannya
     * diserahkan ke SHE & Plant, tapi pengesahannya tetap tanggung jawab atasan
     * di departemen yang membuat pekerjaan itu.
     */
    public function test_jsa_approver_is_creator_dept_heads_or_pjo(): void
    {
        $resolver = app(DocumentParticipantResolver::class);
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $gl = $this->makeUser('group_leader', $ictmd);
        $shIct = $this->makeUser('section_head', $ictmd);
        $shShe = $this->makeUser('section_head', $she);
        $pjo = User::where('nrp', 'PJO-0001')->firstOrFail();

        $doc = app(DocumentService::class)->createDraft($gl, $type, $ictmd, 'JSA Approver');
        $approvers = $resolver->approverCandidates($doc)->pluck('id');

        $this->assertTrue($approvers->contains($shIct->id), 'SH dept PEMBUAT menyetujui JSA');
        $this->assertTrue($approvers->contains($pjo->id), 'PJO tetap boleh menyetujui JSA');
        $this->assertFalse($approvers->contains($shShe->id), 'SH SHE meninjau, bukan menyetujui JSA dept lain');
    }

    /**
     * v3 rev — aturannya per-DEPARTEMEN, bukan "SHE+Plant satu blok". JSA buatan
     * SHE boleh ditinjau GL **PLANT** (bukan departemennya sendiri) dan SH/DH SHE
     * & Plant ("harus dari SH"), tapi TIDAK oleh GL SHE mana pun.
     */
    public function test_jsa_from_she_excludes_own_gl_but_allows_plant_gl_and_heads(): void
    {
        $resolver = app(DocumentParticipantResolver::class);
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();
        $plant = Department::where('code', 'PLANT')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $glShe = $this->makeUser('group_leader', $she);
        $glSheLain = $this->makeUser('group_leader', $she);   // GL SHE lain, bukan pembuat
        $shShe = $this->makeUser('section_head', $she);
        $shPlant = $this->makeUser('section_head', $plant);
        $shIct = $this->makeUser('section_head', $ictmd);
        $glPlant = $this->makeUser('group_leader', $plant);

        $doc = app(DocumentService::class)->createDraft($glShe, $type, $she, 'JSA di SHE');
        $reviewers = $resolver->reviewerCandidates($doc)->pluck('id');

        $this->assertTrue($reviewers->contains($glPlant->id), 'GL Plant boleh: SHE bukan dept-nya');
        $this->assertTrue($reviewers->contains($shShe->id), 'SH SHE jadi peninjau');
        $this->assertTrue($reviewers->contains($shPlant->id), 'SH Plant ikut jadi peninjau');
        $this->assertFalse($reviewers->contains($shIct->id), 'SH ICTMD BUKAN peninjau JSA di SHE');
        $this->assertFalse($reviewers->contains($glShe->id), 'pembuat tak meninjau dokumennya sendiri');
        $this->assertFalse($reviewers->contains($glSheLain->id), 'GL SHE lain pun tidak — sedepartemen dgn dokumen');
    }

    /** Cermin dari test di atas: JSA buatan PLANT boleh ditinjau GL SHE. */
    public function test_jsa_from_plant_excludes_own_gl_but_allows_she_gl(): void
    {
        $resolver = app(DocumentParticipantResolver::class);
        $she = Department::where('code', 'SHE')->firstOrFail();
        $plant = Department::where('code', 'PLANT')->firstOrFail();
        $type = DocumentType::where('code', 'JSA')->firstOrFail();

        $glPlant = $this->makeUser('group_leader', $plant);
        $glPlantLain = $this->makeUser('group_leader', $plant);
        $glShe = $this->makeUser('group_leader', $she);

        $doc = app(DocumentService::class)->createDraft($glPlant, $type, $plant, 'JSA di Plant');
        $reviewers = $resolver->reviewerCandidates($doc)->pluck('id');

        $this->assertTrue($reviewers->contains($glShe->id), 'GL SHE boleh: Plant bukan dept-nya');
        $this->assertFalse($reviewers->contains($glPlant->id), 'pembuat tak meninjau dokumennya sendiri');
        $this->assertFalse($reviewers->contains($glPlantLain->id), 'GL Plant lain pun tidak');
    }

    /**
     * Izin `document.review_jsa` DIBATASI dua lapis: hanya JSA, dan hanya GL
     * SHE/Plant. GL dept lain tak mendapat akses peninjauan sama sekali.
     */
    public function test_only_she_plant_group_leaders_may_review_and_only_jsa(): void
    {
        $ictmd = Department::where('code', 'ICTMD')->firstOrFail();
        $she = Department::where('code', 'SHE')->firstOrFail();

        $glIct = $this->makeUser('group_leader', $ictmd);
        $glShe = $this->makeUser('group_leader', $she);
        $shIct = $this->makeUser('section_head', $ictmd);

        $this->assertTrue($glShe->canReviewJsa(), 'GL SHE boleh meninjau JSA');
        $this->assertFalse($glIct->canReviewJsa(), 'GL dept lain tidak boleh meninjau');

        // GL tak pernah punya izin meninjau PENUH — hanya varian khusus JSA.
        $this->assertFalse($glShe->can('document.review'), 'GL bukan peninjau umum');
        $this->assertTrue($shIct->can('document.review'), 'SH tetap peninjau umum');

        // Menu & rute peninjauan terbuka utk GL SHE, tertutup utk GL dept lain.
        $this->assertTrue(\Illuminate\Support\Facades\Gate::forUser($glShe)->allows('review-access'));
        $this->assertFalse(\Illuminate\Support\Facades\Gate::forUser($glIct)->allows('review-access'));
    }
}
