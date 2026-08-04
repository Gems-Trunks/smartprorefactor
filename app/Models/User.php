<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Spatie\Permission\Traits\HasRoles;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    // HasApiTokens: token Sanctum untuk aplikasi mobile. Sisi web TIDAK memakainya
    // (tetap sesi cookie), jadi penambahan ini tak mengubah perilaku web sedikit pun.
    use HasApiTokens, HasFactory, Notifiable, SoftDeletes, HasRoles;

    // Jabatan (structural identity, PRD v2 §2.1). Drives the approval flow.
    // Catatan: kunci internal 'staff' DIPERTAHANKAN (agar tak memecah kode/data
    // lama); hanya labelnya jadi "Non-Staff" (read-only, tak bisa membuat dokumen).
    public const JABATAN_STAFF = 'staff';
    public const JABATAN_GROUP_LEADER = 'group_leader';
    public const JABATAN_SECTION_HEAD = 'section_head';
    public const JABATAN_DEPARTEMEN_HEAD = 'departemen_head';
    public const JABATAN_PIMPINAN = 'pimpinan';

    public const JABATAN_LABELS = [
        self::JABATAN_STAFF => 'Non-Staff',
        self::JABATAN_GROUP_LEADER => 'Group Leader',
        self::JABATAN_SECTION_HEAD => 'Section Head',
        self::JABATAN_DEPARTEMEN_HEAD => 'Departemen Head',
        self::JABATAN_PIMPINAN => 'Pimpinan',
    ];

    /** Singkatan jabatan untuk kolom sempit di layar ("GL ICTMD"). */
    public const JABATAN_SHORT = [
        self::JABATAN_STAFF => 'Non-Staff',
        self::JABATAN_GROUP_LEADER => 'GL',
        self::JABATAN_SECTION_HEAD => 'SH',
        self::JABATAN_DEPARTEMEN_HEAD => 'DH',
        self::JABATAN_PIMPINAN => 'PJO',
    ];

    protected $fillable = [
        'name',
        'username',
        'nrp',
        'jabatan',
        'jabatan_diajukan',
        'nomor_hp',
        'email',
        'photo_path',
        'password',
        'department_id',
        'status',
        // Saklar bantuan AI pada peninjauan Management Development. WAJIB ada di
        // sini: tanpa masuk fillable, update() mengabaikannya DIAM-DIAM — saklarnya
        // tampak tertekan di layar tapi nilainya tak pernah tersimpan.
        'ai_review_enabled',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function department(): BelongsTo
    {
        return $this->belongsTo(Department::class);
    }

    /** URL foto profil (avatar) bila ada, jika tidak null. */
    public function photoUrl(): ?string
    {
        return $this->photo_path ? \Illuminate\Support\Facades\Storage::url($this->photo_path) : null;
    }

    public function documents(): HasMany
    {
        return $this->hasMany(Document::class, 'created_by');
    }

    /** Rentang cuti / off day / dinas luar (FITUR-BARU-v4 §6). */
    public function offDays(): HasMany
    {
        return $this->hasMany(UserOffDay::class);
    }

    public function isActive(): bool
    {
        return $this->status === 'active';
    }

    /**
     * Akun peninjau Management Development yang aktif — SASARAN NOTIFIKASI.
     *
     * Sengaja memilih lewat PERAN, bukan izin `document.review_md`. Admin
     * memegang SELURUH izin, jadi pemilihan berbasis izin ikut menjaring Admin
     * dan membuatnya dibanjiri notifikasi tiap ada SOP — bukan itu maksudnya.
     *
     * Pembagiannya: **hak akses** halaman MD tetap dijaga izin (fleksibel, bisa
     * ditempelkan ke unit mana pun kelak), sedangkan **sasaran notifikasi**
     * memakai peran (tepat sasaran).
     *
     * Biasanya hanya berisi SATU akun bersama, dipakai siapa pun di departemen
     * itu. Tetap dikembalikan sebagai koleksi supaya menambah akun kedua kelak
     * tak menuntut perubahan kode.
     */
    public function scopePeninjauMd(Builder $query): Builder
    {
        return $query->where('status', 'active')
            ->whereHas('roles', fn ($q) => $q->where('name', 'management_development'));
    }

    /** Label jabatan yang layak dibaca manusia (bukan kunci internal). */
    public function jabatanLabel(): string
    {
        return self::JABATAN_LABELS[$this->jabatan] ?? (string) $this->jabatan;
    }

    /**
     * Nama jabatan gaya dokumen resmi. Sama dengan {@see jabatanLabel()}, kecuali
     * `pimpinan` yang di dokumen SELALU ditulis "PJO" (CLAUDE.md §6 menyebutnya
     * "pimpinan/PJO"). Dipisah agar tampilan lain tetap memakai label biasa.
     */
    private function jabatanFormalLabel(): string
    {
        return $this->jabatan === self::JABATAN_PIMPINAN ? 'PJO' : $this->jabatanLabel();
    }

    /**
     * "Group Leader (ICTMD)" — dipakai di kolom JABATAN halaman pengesahan
     * SOP/SP/IK dan baris "Jabatan :" pada blok TTD JSA.
     * PJO tidak punya departemen → cukup "PJO", tanpa kurung kosong.
     */
    public function jabatanWithDepartment(): string
    {
        $jabatan = $this->jabatanFormalLabel();
        $dept = $this->department?->code;

        return $dept ? "{$jabatan} ({$dept})" : $jabatan;
    }

    /** "GL ICTMD" — bentuk ringkas untuk kolom sempit di layar. */
    public function jabatanShort(): string
    {
        $jabatan = self::JABATAN_SHORT[$this->jabatan] ?? $this->jabatanFormalLabel();
        $dept = $this->department?->code;

        return $dept ? "{$jabatan} {$dept}" : $jabatan;
    }

    /**
     * Boleh meninjau dokumen JSA (dan HANYA JSA)?
     *
     * Lapis 1 — izin `document.review_jsa` (dipegang role Group Leader).
     * Lapis 2 — departemennya SHE atau Plant. Izin menempel ke PERAN, jadi
     * semua GL memilikinya; batas departemen tak bisa datang dari izin dan
     * harus dicek di sini.
     *
     * Peninjauan per jenis dokumen tetap dijaga ReviewController; siapa yang
     * boleh DIPILIH sebagai peninjau ditentukan DocumentParticipantResolver.
     */
    public function canReviewJsa(): bool
    {
        return $this->can('document.review_jsa')
            && in_array($this->department?->code, ['SHE', 'PLANT'], true);
    }

    /** "Angga Margi Saputro - GL ICTMD" — satu baris untuk daftar & dropdown. */
    public function nameWithJabatan(): string
    {
        return $this->name.' - '.$this->jabatanShort();
    }

    /**
     * Boleh menyetujui pendaftaran akun dari SELURUH departemen?
     *
     * Admin IT (user.manage) dan PJO. PJO sengaja dikenali lewat PERANnya,
     * bukan lewat departemen: PJO memang TIDAK punya departemen (CLAUDE.md §6),
     * sehingga penyaringan `department_id` selalu menghasilkan daftar KOSONG.
     * Itulah sebabnya dulu PJO tak pernah bisa menyetujui akun meski sudah
     * memegang izin `user.approve_registration`.
     */
    public function approvesAllDepartments(): bool
    {
        return $this->can('user.manage')
            || $this->hasRole(\Database\Seeders\RolePermissionSeeder::ROLE_PIMPINAN);
    }

    /**
     * Pendaftar berstatus `pending` yang boleh dilihat/ditindak oleh $actor.
     * Dipakai bersama oleh halaman Persetujuan Akun & kartu antrean dashboard
     * agar keduanya tak mungkin memakai aturan yang berbeda.
     */
    public function scopePendingVisibleTo(Builder $query, self $actor): Builder
    {
        return $query->where('status', 'pending')
            ->unless($actor->approvesAllDepartments(),
                fn (Builder $q) => $q->where('department_id', $actor->department_id));
    }
}
