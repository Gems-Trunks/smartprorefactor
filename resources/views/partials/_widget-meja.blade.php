{{--
| "Menunggu di Meja" — rel kemajuan, BUKAN daftar.
|
| Tiga kartu berdiri di kolom yang sama, jadi masing-masing bentuknya menyatakan
| isinya: Log Aktivitas = garis waktu (yang sudah lewat), kartu ini = rel
| (posisi dalam perjalanan), Masukan = kutipan (suara orang).
|
| Yang layak diingat dari kartu ini adalah UMUR — berapa lama sebuah dokumen
| diam. Karena itu tiap baris dipimpin rel bersegmen yang terisi sampai tahap
| sekarang, dengan angka umur di ujung kanan yang menghangat sendiri.
--}}
<div class="card border-0 shadow-sm mt-3">
    <div class="card-header bg-transparent pb-0 d-flex justify-content-between align-items-start">
        <div>
            <h6 class="fw-bold mb-0">Menunggu di Meja</h6>
            <p class="text-sm text-muted mb-0"><i class="bi bi-hourglass-split"></i> dokumen yang sedang berjalan</p>
        </div>
        @if ($menungguDiMeja->isNotEmpty())
            <span class="badge bg-su-blue">{{ $menungguDiMeja->count() }}</span>
        @endif
    </div>
    <div class="card-body pt-3">
        @forelse ($menungguDiMeja as $baris)
            @php
                $d = $baris['dokumen'];

                // Rel hanya memajang tahap yang BENAR-BENAR dilalui jenis ini:
                // segmen MD muncul cuma bila Document::perluTinjauanMd() benar
                // (saat ini SOP), sehingga rel JSA tak pernah menjanjikan tahap
                // yang tak pernah ada dalam alurnya.
                $tahap = array_values(array_filter([
                    'Dibuat', 'Ditinjau', $d->perluTinjauanMd() ? 'MD' : null, 'Disetujui',
                ]));
                $sekarang = match ($d->status) {
                    'waiting_for_review', 'in_review' => 'Ditinjau',
                    'verifikasi_md' => 'MD',
                    default => 'Disetujui',
                };
                $i = array_search($sekarang, $tahap, true);
                $i = $i === false ? 1 : $i;

                $umur = $baris['umur'];
                $kelasUmur = $umur >= 7 ? ' is-lama' : ($umur >= 3 ? ' is-sedang' : '');
            @endphp
            <div class="pp-meja-baris">
                <div class="d-flex align-items-center gap-2">
                    <div class="pp-rail" title="{{ implode(' → ', $tahap) }} · sekarang: {{ $sekarang }}">
                        @foreach ($tahap as $n => $nama)
                            <span class="pp-rail-seg{{ $n <= $i ? ' is-lewat' : '' }}"></span>
                        @endforeach
                    </div>
                    <span class="pp-umur{{ $kelasUmur }}">{{ $umur < 1 ? 'hari ini' : $umur.' hari' }}</span>
                </div>
                <a href="{{ route('documents.show', $d) }}" class="font-monospace text-xs text-decoration-none d-block mt-1">{{ $d->displayNumber() }}</a>
                <div class="text-xs text-muted">
                    {{ $d->statusLabel() }}@if ($baris['pemegang']) · {{ $baris['pemegang'] }}@endif
                </div>
            </div>
        @empty
            <div class="text-center text-muted py-3">
                <i class="bi bi-hourglass fs-3 d-block mb-2"></i>
                <div class="text-sm">Tak ada dokumen yang sedang berjalan.</div>
                <div class="text-xs">Dokumen yang sudah dikirim muncul di sini beserta umurnya.</div>
            </div>
        @endforelse
    </div>
</div>
