<?php

namespace App\Services;

use App\Models\Document;
use App\Models\DocumentFeedback;
use App\Models\User;
use App\Notifications\DocumentNotification;
use Illuminate\Support\Collection;

/**
 * Masukan lapangan Non-Staff (FITUR-BARU-v4 §3 & §5).
 *
 * Dipakai DUA pintu masuk — halaman web "Dokumen Berlaku" dan API aplikasi
 * mobile. Logikanya ditaruh di sini supaya keduanya mustahil memakai aturan
 * penomoran atau notifikasi yang berbeda (CLAUDE.md §3).
 */
class DocumentFeedbackService
{
    public function __construct(private readonly AuditService $audit) {}

    /** Kirim satu masukan atas dokumen Berlaku, lalu beri tahu SH/DH-nya. */
    public function kirim(Document $document, User $pengirim, string $isi): DocumentFeedback
    {
        $feedback = DocumentFeedback::create([
            'feedback_number' => $this->nomorBaru(),
            'document_id' => $document->id,
            'user_id' => $pengirim->id,
            'isi' => $isi,
            'status' => 'baru',
        ]);

        $this->audit->log('feedback.create', $document->id, [
            'feedback_number' => $feedback->feedback_number,
        ]);

        foreach ($this->penerima($document) as $penerima) {
            $penerima->notify(new DocumentNotification(
                $document,
                "Masukan baru {$feedback->feedback_number} pada {$document->displayNumber()} dari {$pengirim->name}.",
                'bi-chat-left-dots',
                'documents.published',
            ));
        }

        return $feedback;
    }

    /**
     * Adopsi masukan menjadi bahan revisi (§5): statusnya jadi `diadopsi` dan
     * tertaut ke dokumen revisi yang lahir darinya, sehingga pertanyaan "kenapa
     * dokumen ini direvisi?" bisa dijawab sampai ke masukan pemicunya.
     *
     * @param  Collection<int, DocumentFeedback>  $masukan
     */
    public function adopsi(Collection $masukan, Document $revisi, User $pengaju): void
    {
        foreach ($masukan as $item) {
            $item->update([
                'status' => 'diadopsi',
                'replied_by' => $pengaju->id,
                'replied_at' => now(),
                'revision_document_id' => $revisi->id,
            ]);

            // Pengirimnya diberi tahu masukannya berujung ke mana — tanpa itu
            // orang lapangan berhenti mengirim masukan (FITUR-BARU-v4 §3).
            $item->user?->notify(new DocumentNotification(
                $revisi,
                "Masukan Anda {$item->feedback_number} diadopsi menjadi revisi {$revisi->displayNumber()}.",
                'bi-check2-circle',
                'documents.published',
            ));
        }
    }

    /**
     * Rangkai alasan revisi dari tulisan pengaju + masukan yang dicentang.
     * Nomor masukannya ikut ditulis agar pembuat bisa menelusuri asalnya.
     *
     * @param  Collection<int, DocumentFeedback>  $masukan
     */
    public function alasanRevisi(?string $alasan, Collection $masukan): string
    {
        $baris = array_filter([$alasan]);

        foreach ($masukan as $item) {
            $baris[] = "[{$item->feedback_number}] {$item->isi}";
        }

        return implode("\n", $baris);
    }

    /**
     * Nomor masukan yang dibaca manusia: MSK-2026-0001, berurut per tahun.
     *
     * ponytail: dihitung dari nomor terbesar tahun berjalan (bukan sequence
     * tabel) — dua pengiriman pada detik yang sama bisa bertabrakan dan ditolak
     * unique index. Untuk aplikasi internal seukuran ini itu tak pernah terjadi;
     * kalau kelak perlu, bungkus dengan lockForUpdate.
     */
    private function nomorBaru(): string
    {
        $tahun = now()->format('Y');
        $terakhir = DocumentFeedback::where('feedback_number', 'like', "MSK-{$tahun}-%")
            ->max('feedback_number');

        return sprintf('MSK-%s-%04d', $tahun, $terakhir ? ((int) substr($terakhir, -4)) + 1 : 1);
    }

    /**
     * Siapa yang perlu tahu ada masukan baru: SH/DH departemen dokumen itu —
     * merekalah yang berwenang mengajukan revisi (CLAUDE.md §6).
     *
     * PJO sengaja TIDAK ikut selama departemennya punya SH/DH: ia tak punya
     * departemen dan hanya menyetujui, sehingga akan dibanjiri masukan dari 7
     * departemen tanpa bisa menindak.
     *
     * TAPI bila departemen itu BELUM punya SH/DH aktif — departemen baru, atau
     * atasannya sedang dinonaktifkan — daftarnya kosong dan masukan tersimpan
     * tanpa ada satu orang pun yang tahu. Dalam keadaan itu barulah jatuh ke
     * pemegang `document.view_all` (PJO & Admin), supaya masukan lapangan tak
     * pernah masuk ke ruang hampa.
     *
     * @return \Illuminate\Support\Collection<int, User>
     */
    private function penerima(Document $document)
    {
        $heads = User::where('status', 'active')
            ->where('department_id', $document->department_id)
            ->whereIn('jabatan', [User::JABATAN_SECTION_HEAD, User::JABATAN_DEPARTEMEN_HEAD])
            ->get();

        if ($heads->isNotEmpty()) {
            return $heads;
        }

        return User::where('status', 'active')
            ->get()
            ->filter(fn (User $u) => $u->can('document.view_all'))
            ->values();
    }
}
