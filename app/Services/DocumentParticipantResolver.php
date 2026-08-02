<?php

namespace App\Services;

use App\Models\Department;
use App\Models\Document;
use App\Models\User;
use Database\Seeders\RolePermissionSeeder as Roles;
use Illuminate\Support\Collection;

/**
 * Kandidat PENINJAU & PENYETUJU sesuai matriks docs/aturan-alur-v2.md.
 *
 * Terpusat di satu tempat agar mudah diubah: SOP/IK/SP memakai dept sendiri;
 * JSA memperlakukan dept SHE & Plant secara khusus (lintas-departemen).
 */
class DocumentParticipantResolver
{
    private const HEAD_ROLES = [Roles::ROLE_SECTION_HEAD, Roles::ROLE_DEPARTEMEN_HEAD];

    /** ID departemen SHE & Plant (khusus JSA). */
    private function specialDeptIds(): array
    {
        return Department::whereIn('code', ['SHE', 'PLANT'])->pluck('id')->all();
    }

    /** SH/DH pada departemen tertentu. */
    private function heads(array $deptIds): Collection
    {
        return User::with('department')->where('status', 'active')
            ->whereIn('department_id', array_values(array_filter($deptIds)))
            ->whereHas('roles', fn ($q) => $q->whereIn('name', self::HEAD_ROLES))
            ->get();
    }

    /** Group Leader pada departemen tertentu (peninjau JSA lintas-dept). */
    private function groupLeaders(array $deptIds): Collection
    {
        return User::with('department')->where('status', 'active')
            ->whereIn('department_id', array_values(array_filter($deptIds)))
            ->whereHas('roles', fn ($q) => $q->where('name', Roles::ROLE_GROUP_LEADER))
            ->get();
    }

    /** Pimpinan (PJO). */
    private function pjo(): Collection
    {
        return User::with('department')->where('status', 'active')
            ->whereHas('roles', fn ($q) => $q->where('name', Roles::ROLE_PIMPINAN))
            ->get();
    }

    private function sortUnique(Collection $c): Collection
    {
        return $c->unique('id')->sortBy('name')->values();
    }

    /**
     * Kandidat PENINJAU. PJO TIDAK PERNAH meninjau — dia hanya penyetuju.
     */
    public function reviewerCandidates(Document $document): Collection
    {
        $dept = $document->department_id;

        // JSA (v3 rev) — peninjauan dipegang SHE & Plant, bukan dept pembuat.
        // Aturannya per-DEPARTEMEN, bukan "SHE+Plant sebagai satu blok":
        //   • GL SHE & Plant meninjau JSA departemen LAIN — TAK PERNAH
        //     departemennya sendiri (tak menilai pekerjaan timnya sendiri).
        //     Jadi JSA buatan SHE tetap boleh ditinjau GL PLANT, dan sebaliknya.
        //   • JSA buatan SHE/Plant sendiri WAJIB punya jalur SH/DH ("harus dari
        //     SH"), jadi SH/DH SHE & Plant ikut jadi kandidat.
        // Pembuat mustahil masuk daftarnya sendiri: GL departemennya dibuang, dan
        // pembuat selalu GL (bukan SH/DH).
        if ($document->type->code === 'JSA') {
            $special = $this->specialDeptIds();
            $glDeptLain = $this->groupLeaders(array_values(array_diff($special, [$dept])));
            $heads = in_array($dept, $special, true) ? $this->heads($special) : collect();

            return $this->sortUnique($glDeptLain->merge($heads));
        }

        // SOP / IK / SP → SH/DH dept sendiri.
        return $this->sortUnique($this->heads([$dept]));
    }

    /** Kandidat PENYETUJU. PJO selalu boleh menyetujui dokumen apa pun. */
    public function approverCandidates(Document $document): Collection
    {
        $code = $document->type->code;

        // SOP → PJO saja.
        if ($code === 'SOP') {
            return $this->sortUnique($this->pjo());
        }

        // JSA (v3 rev) → SH/DH departemen PEMBUAT, atau PJO. Peninjauannya
        // memang diserahkan ke SHE & Plant, tapi pengesahannya tetap tanggung
        // jawab atasan di departemen yang membuat pekerjaan itu.
        if ($code === 'JSA') {
            return $this->sortUnique($this->heads([$document->department_id])->merge($this->pjo()));
        }

        // IK / SP → SH/DH dept sendiri SAJA (satu orang meninjau sekaligus
        // menyetujui; PJO tidak terlibat) — referensi PPA-ADRO-SP/IK.
        return $this->sortUnique($this->heads([$document->department_id]));
    }

    /** Validasi: apakah $userId kandidat sah sebagai peninjau/penyetuju? */
    public function isValidReviewer(Document $document, ?int $userId): bool
    {
        return $userId !== null && $this->reviewerCandidates($document)->contains('id', $userId);
    }

    public function isValidApprover(Document $document, ?int $userId): bool
    {
        return $userId !== null && $this->approverCandidates($document)->contains('id', $userId);
    }
}
