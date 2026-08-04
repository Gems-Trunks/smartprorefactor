<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Satu rentang ketidaktersediaan seseorang (FITUR-BARU-v4 §6).
 *
 * Rentangnya INKLUSIF di kedua ujung — off sehari berarti `mulai == sampai`.
 * Semua perbandingan tanggal di kelas ini memakai bentuk `Y-m-d` (bukan
 * datetime) supaya jam tak pernah ikut menentukan; seseorang yang off "hari
 * ini" tetap off pada pukul 23.00.
 */
class UserOffDay extends Model
{
    protected $fillable = ['user_id', 'jenis', 'mulai', 'sampai', 'catatan'];

    protected $casts = [
        'mulai' => 'date',
        'sampai' => 'date',
    ];

    public const JENIS_LABELS = [
        'cuti' => 'Cuti',
        'off_day' => 'Off day',
        'dinas_luar' => 'Dinas luar',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** Rentang yang MENCAKUP tanggal tertentu. */
    public function scopeAktifPada(Builder $query, \DateTimeInterface|string $tanggal): Builder
    {
        $hari = $tanggal instanceof \DateTimeInterface
            ? $tanggal->format('Y-m-d')
            : (string) $tanggal;

        return $query->whereDate('mulai', '<=', $hari)->whereDate('sampai', '>=', $hari);
    }

    /** Rentang yang belum berakhir — sedang berjalan ATAU akan datang. */
    public function scopeBelumBerakhir(Builder $query): Builder
    {
        return $query->whereDate('sampai', '>=', now()->toDateString());
    }

    /** Bertindih dengan rentang lain? Dipakai memvalidasi pengajuan baru. */
    public function scopeBertindih(Builder $query, string $mulai, string $sampai): Builder
    {
        // Dua rentang bertindih bila masing-masing mulai sebelum yang lain
        // berakhir — satu perbandingan, bukan empat kasus terpisah.
        return $query->whereDate('mulai', '<=', $sampai)->whereDate('sampai', '>=', $mulai);
    }

    public function jenisLabel(): string
    {
        return self::JENIS_LABELS[$this->jenis] ?? $this->jenis;
    }

    /** "4–6 Agustus 2026" atau "4 Agustus 2026" bila hanya sehari. */
    public function rentangLabel(): string
    {
        if ($this->mulai->isSameDay($this->sampai)) {
            return $this->mulai->translatedFormat('j F Y');
        }

        // Bulan & tahun tak diulang bila sama: "4–6 Agustus 2026".
        $awal = $this->mulai->isSameMonth($this->sampai)
            ? $this->mulai->translatedFormat('j')
            : $this->mulai->translatedFormat('j F');

        return $awal.'–'.$this->sampai->translatedFormat('j F Y');
    }
}
