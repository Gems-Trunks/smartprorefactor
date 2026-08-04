<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Bentuk masukan lapangan yang dikirim ke aplikasi mobile.
 *
 * Kuncinya Indonesia dan seragam dengan DocumentResource (`judul`,
 * `no_dokumen`) — layar masukan di mobile memang ditulis ulang untuk SmartPro,
 * jadi tak ada alias kontrak lama yang perlu dipertahankan di sini.
 *
 * @mixin \App\Models\DocumentFeedback
 */
class FeedbackResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'nomor' => $this->feedback_number,
            'judul' => $this->document?->title,
            'no_dokumen' => $this->document?->displayNumber(),
            'isi' => $this->isi,
            'status' => $this->status,
            'status_label' => $this->statusLabel(),
            'balasan' => $this->balasan,
            'tanggal' => $this->created_at?->toDateTimeString(),
        ];
    }
}
