{{--
| Masukan lapangan — ditampilkan sebagaimana KALIMAT, bukan baris tabel.
|
| Isinya ucapan orang lapangan, jadi bentuknya kutipan: tanda kutip gantung,
| atribusi di bawahnya. Dua wajah, dipilih dari jabatan pembacanya:
|
|   • SH/DH     — masukan sedepartemen yang BELUM ditindak. Tiap baris menaut ke
|                 halaman dokumen, tempat form balasan (`_masukan-list`) sudah
|                 ada — tak ada jalur tindakan baru yang dibuat di sini.
|   • Non-Staff — kiriman sendiri; balasan SH/DH muncul menjorok di bawah
|                 kutipannya, membentuk percakapan dua giliran.
--}}
@php $sayaNonStaff = $user->jabatan === \App\Models\User::JABATAN_STAFF; @endphp

<div class="card border-0 shadow-sm mt-3">
    <div class="card-header bg-transparent pb-0 d-flex justify-content-between align-items-start">
        <div>
            <h6 class="fw-bold mb-0">{{ $sayaNonStaff ? 'Masukan Saya' : 'Masukan Lapangan' }}</h6>
            <p class="text-sm text-muted mb-0">
                <i class="bi bi-chat-quote"></i>
                {{ $sayaNonStaff ? 'kiriman Anda & balasannya' : 'belum ditindak' }}
            </p>
        </div>
        @if ($masukanWidget->isNotEmpty())
            <span class="badge bg-su-yellow">{{ $masukanWidget->count() }}</span>
        @endif
    </div>
    <div class="card-body pt-3">
        @forelse ($masukanWidget as $m)
            @php
                $tautan = $m->document ? route('documents.show', $m->document) : null;
                $umur = $m->created_at?->diffForHumans(short: true);
            @endphp
            <div class="pp-kutip">
                @if ($tautan && ! $sayaNonStaff)
                    <a href="{{ $tautan }}" class="pp-kutip-isi text-decoration-none">{{ $m->isi }}</a>
                @else
                    <div class="pp-kutip-isi">{{ $m->isi }}</div>
                @endif

                <div class="pp-kutip-atribusi">
                    @unless ($sayaNonStaff)
                        <span class="fw-semibold">{{ $m->user->name ?? '—' }}</span> ·
                    @endunless
                    <span class="font-monospace">{{ $m->document?->displayNumber() ?? '—' }}</span>
                    @if ($umur) · {{ $umur }} @endif
                </div>

                @if ($sayaNonStaff)
                    <div class="mt-1">
                        <span class="badge bg-body-secondary text-body-secondary fw-normal">{{ $m->statusLabel() }}</span>
                    </div>
                    @if (filled($m->balasan))
                        <div class="pp-kutip-balasan">
                            <i class="bi bi-reply"></i> {{ $m->balasan }}
                        </div>
                    @endif
                @endif
            </div>
        @empty
            <div class="text-center text-muted py-3">
                <i class="bi bi-chat-left-dots fs-3 d-block mb-2"></i>
                @if ($sayaNonStaff)
                    <div class="text-sm">Anda belum mengirim masukan.</div>
                    <div class="text-xs">Buka <a href="{{ route('documents.published') }}" class="text-decoration-none">Dokumen Berlaku</a> lalu pilih Beri Masukan.</div>
                @else
                    <div class="text-sm">Tak ada masukan yang menunggu.</div>
                    <div class="text-xs">Masukan baru dari lapangan muncul di sini.</div>
                @endif
            </div>
        @endforelse
    </div>
</div>
