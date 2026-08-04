<?php

namespace App\Http\Controllers;

use App\Models\Document;
use App\Models\UserOffDay;
use App\Notifications\DocumentNotification;
use App\Services\AuditService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Pengajuan off: cuti, off day, dinas luar (FITUR-BARU-v4 §6).
 *
 * LANGSUNG BERLAKU tanpa persetujuan (ketetapan pemilik): ini sinyal
 * penjadwalan, bukan cuti kepegawaian — cuti resmi tetap urusan HCGA.
 * Penjaganya konfirmasi di layar, bukan antrean persetujuan baru.
 *
 * Off menghalangi PENUGASAN BARU saja. Dokumen yang sedang ditinjau TETAP
 * menjadi tanggung jawab orang itu; yang dilakukan sistem hanyalah memberi
 * tahu para pembuatnya.
 */
class OffDayController extends Controller
{
    public function __construct(private readonly AuditService $audit) {}

    public function store(Request $request): RedirectResponse
    {
        $user = $request->user();

        $data = $request->validate([
            'jenis' => ['required', Rule::in(array_keys(UserOffDay::JENIS_LABELS))],
            // Off kemarin tak ada gunanya dicatat — yang dijadwalkan hanya ke depan.
            'mulai' => ['required', 'date', 'after_or_equal:today'],
            // 60 hari: cukup untuk cuti panjang, tapi salah ketik TAHUN tak
            // membuat seseorang hilang dari daftar peninjau selamanya.
            'sampai' => ['required', 'date', 'after_or_equal:mulai', 'before_or_equal:'.now()->addDays(60)->toDateString()],
            'catatan' => ['nullable', 'string', 'max:255'],
        ], [
            'mulai.after_or_equal' => 'Tanggal mulai tidak boleh sebelum hari ini.',
            'sampai.after_or_equal' => 'Tanggal selesai tidak boleh sebelum tanggal mulai.',
            'sampai.before_or_equal' => 'Rentang off paling lama 60 hari ke depan.',
        ], ['jenis' => 'jenis', 'mulai' => 'tanggal mulai', 'sampai' => 'tanggal selesai']);

        // Bertindih → tunjukkan YANG MANA, supaya orangnya tahu apa yang harus
        // dibatalkan lebih dulu alih-alih menebak.
        $bentrok = $user->offDays()->bertindih($data['mulai'], $data['sampai'])->first();
        if ($bentrok) {
            return back()->withInput()->withErrors([
                'mulai' => "Anda sudah punya {$bentrok->jenisLabel()} {$bentrok->rentangLabel()}. Batalkan dulu yang itu bila mau menggantinya.",
            ]);
        }

        $off = $user->offDays()->create($data);

        $this->audit->log('off.create', null, [
            'jenis' => $off->jenis,
            'mulai' => $off->mulai->toDateString(),
            'sampai' => $off->sampai->toDateString(),
        ]);

        $this->beriTahuPembuat($request, $off);

        return back()->with('status',
            "{$off->jenisLabel()} {$off->rentangLabel()} tercatat. Anda tidak muncul sebagai peninjau yang bisa dipilih selama rentang itu.");
    }

    public function destroy(Request $request, UserOffDay $off): RedirectResponse
    {
        // Hanya pemiliknya sendiri. Off orang lain bukan urusan siapa pun —
        // termasuk atasannya, sebab ini bukan alur persetujuan.
        abort_unless($off->user_id === $request->user()->id, 403);

        $label = $off->jenisLabel().' '.$off->rentangLabel();
        $off->delete();

        $this->audit->log('off.cancel', null, ['rentang' => $label]);

        return back()->with('status', "{$label} dibatalkan. Anda kembali muncul sebagai peninjau yang bisa dipilih.");
    }

    /**
     * Dokumen yang sedang ditinjau TIDAK ditarik — pembuatnya cukup diberi tahu
     * supaya ia tak menunggu tanpa penjelasan.
     */
    private function beriTahuPembuat(Request $request, UserOffDay $off): void
    {
        $dokumen = Document::with('creator')
            ->where('reviewer_id', $request->user()->id)
            ->whereIn('status', ['waiting_for_review', 'in_review'])
            ->get();

        $sampai = $off->sampai->translatedFormat('j M');

        foreach ($dokumen as $doc) {
            $doc->creator?->notify(new DocumentNotification(
                $doc,
                "Peninjau {$request->user()->name} off sampai {$sampai}. {$doc->displayNumber()} tetap di tangannya.",
                'bi-calendar-x',
                'documents.index',
            ));
        }
    }
}
