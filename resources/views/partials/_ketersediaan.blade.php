{{--
    Kartu "Ketersediaan Saya" + modal Ajukan Off (FITUR-BARU-v4 §6).

    Ditempatkan di dashboard, bukan di halaman tersendiri: menyatakan diri off
    adalah tindakan sepuluh detik yang dilakukan sambil lalu, bukan tujuan
    kunjungan. Menu sidebar baru justru membuatnya terasa seperti urusan besar.

    Bentuknya KALENDER, bukan pita lurus seperti di papan pemilihan peninjau.
    Alasannya beda tugas: di sini pertanyaannya "kapan saya libur?" — dan
    kalender adalah bentuk yang setiap orang sudah bisa membacanya. Di papan
    pertanyaannya "siapa yang paling cepat bisa?", yang menuntut hari sejajar
    antar-orang. Warnanya tetap sama, jadi keadaannya tetap dikenali.

    Butuh: $ketersediaanSaya (dari ReviewerAvailability::untukSatu()),
           $offSaya (koleksi UserOffDay yang belum berakhir)
--}}
@php
    $sedangOff = $ketersediaanSaya['off'];
    $pita = $ketersediaanSaya['pita'];

    // Meteran beban HANYA untuk yang benar-benar meninjau. PJO tak pernah
    // meninjau (ia penyetuju), jadi meterannya akan selamanya `○○` — angka
    // yang tak berarti apa-apa. Ini bug yang sama dengan yang sudah diperbaiki
    // di baris penyetuju pada papan; di sini sempat terlewat.
    $meninjau = auth()->user()->can('document.review') || auth()->user()->canReviewJsa();

    // Nama hari diambil dari tanggal SUNGGUHAN pada baris pertama, bukan
    // ditulis tetap "Sen…Min" — pita selalu mulai HARI INI, jadi kolom pertama
    // belum tentu Senin.
    $namaHari = collect($pita)->take(7);
@endphp

@include('partials._pita-style')

<div class="card border-0 shadow-sm h-100">
    <div class="card-header bg-white d-flex justify-content-between align-items-center flex-wrap gap-2">
        <span class="fw-bold"><i class="bi bi-calendar-check"></i> Ketersediaan Saya</span>
        <button class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#modalOff">
            <i class="bi bi-calendar-plus"></i> Ajukan Off
        </button>
    </div>

    <div class="card-body">
        <div class="row g-4">
            {{-- KIRI: kalender 2 minggu. Grid `repeat(7, 1fr)` mengisi penuh
                 kolomnya, jadi nama hari punya ruang dan tak ada lagi lebar
                 kartu yang menganggur. --}}
            <div class="col-lg-7">
                <div class="pp-kal mb-1">
                    @foreach ($namaHari as $sel)
                        <div class="pp-kal-nama">{{ $sel['tanggal']->translatedFormat('D') }}</div>
                    @endforeach
                </div>

                <div class="pp-kal">
                    @foreach ($pita as $sel)
                        {{-- Tiap tanggal adalah TOMBOL: menekannya membuka modal
                             Ajukan Off dengan tanggal itu sudah terisi. Kalender
                             berhenti jadi papan-baca dan menjadi pintu masuk.

                             AKHIR PEKAN TAK DIBEDAKAN sama sekali dari hari kerja
                             (ketetapan pemilik): sama-sama berstrip, sama warnanya,
                             sama bingkainya, dan sama-sama bisa diklik — orang
                             memang bisa mengajukan cuti yang melintasi akhir pekan.
                             Keterangannya tetap ada di `title`. --}}
                        <button type="button"
                                class="pp-kal-sel{{ $loop->first ? ' is-hari-ini' : '' }}"
                                data-tanggal="{{ $sel['tanggal']->toDateString() }}"
                                title="{{ $sel['label'] }} · klik untuk mengajukan off">
                            <span class="pp-kal-tgl">{{ $sel['tanggal']->format('j') }}</span>
                            <span class="pp-kal-tanda pp-av-{{ $sel['status'] }}"></span>
                        </button>
                    @endforeach
                </div>

                {{-- Dua entri, dan memang tinggal dua keadaan yang dibedakan
                     kalender ini: orangnya ada, atau sedang off. "Kantor tutup"
                     tak lagi punya rupa sendiri, jadi tak ada yang perlu
                     dijelaskan; ajakan "klik tanggal" sudah ada di `title`
                     tiap sel. --}}
                <div class="pp-av-legenda mt-2">
                    <span><i class="pp-av-off"></i> cuti/off</span>
                    <span><i class="pp-av-tersedia"></i> tersedia</span>
                </div>
            </div>

            {{-- KANAN: ruang yang dulu menganggur — status, beban, dan daftar off. --}}
            <div class="col-lg-5">
                {{-- Pil status memakai `tersedia` & `alasan` yang SAMA dengan papan
                     pemilihan peninjau. Dulu ia hanya membaca `off`, sehingga orang
                     yang PENUH tetap tertulis "Tersedia" padahal GL sudah tak bisa
                     memilihnya — kartu ini membantah papan. --}}
                @if ($ketersediaanSaya['tersedia'])
                    <span class="badge bg-success"><i class="bi bi-check2-circle"></i> Tersedia</span>
                @else
                    <span class="badge bg-warning text-dark">
                        <i class="bi {{ $sedangOff ? 'bi-calendar-x' : 'bi-hourglass-split' }}"></i>
                        {{ $ketersediaanSaya['alasan'] }}
                    </span>
                @endif

                @if ($meninjau && $ketersediaanSaya['batas'] > 0)
                    <div class="small mt-2">
                        <span class="text-muted">Beban tinjau</span>
                        @for ($i = 0; $i < $ketersediaanSaya['batas']; $i++)
                            <i class="bi {{ $i < $ketersediaanSaya['beban'] ? 'bi-circle-fill' : 'bi-circle' }}"
                               style="font-size:.5rem;vertical-align:middle"></i>
                        @endfor
                        <span class="text-muted">— {{ $ketersediaanSaya['beban'] }} dari {{ $ketersediaanSaya['batas'] }} dokumen</span>
                    </div>
                @endif

                @unless ($ketersediaanSaya['tersedia'])
                    <div class="alert alert-light border small py-2 mt-3 mb-0">
                        <i class="bi bi-info-circle"></i>
                        @if (! $meninjau)
                            {{-- Penyetuju (PJO) tak pernah terhalang: memblokirnya berarti
                                 seluruh SOP di 7 departemen berhenti bisa dikirim. --}}
                            Jadwal ini hanya KETERANGAN — Anda tetap bisa dipilih sebagai penyetuju.
                            Pembuat dokumen melihatnya supaya tahu kapan Anda kembali.
                        @elseif ($sedangOff)
                            Anda tidak muncul sebagai peninjau yang bisa dipilih sampai
                            <strong>{{ $ketersediaanSaya['kembali']->translatedFormat('l, j F') }}</strong>.
                            Dokumen yang sedang Anda tinjau tetap menjadi tanggung jawab Anda.
                        @else
                            Anda tidak muncul sebagai peninjau yang bisa dipilih sampai salah satu dokumen
                            yang Anda pegang selesai ditinjau.
                        @endif
                    </div>
                @endunless

                <div class="fw-semibold small mt-3 mb-2">Off yang tercatat</div>
                @forelse ($offSaya as $off)
                    <div class="d-flex justify-content-between align-items-center border rounded px-2 py-1 mb-1">
                        <span class="small">
                            <span class="fw-semibold">{{ $off->jenisLabel() }}</span>
                            <span class="text-muted">· {{ $off->rentangLabel() }}</span>
                            @if ($off->catatan)<span class="text-muted d-block" style="font-size:.75rem">{{ $off->catatan }}</span>@endif
                        </span>
                        <form method="POST" action="{{ route('off.destroy', $off) }}"
                              data-confirm="Batalkan {{ $off->jenisLabel() }} {{ $off->rentangLabel() }}? Anda langsung muncul lagi sebagai peninjau yang bisa dipilih."
                              data-confirm-title="Batalkan off?" data-confirm-ok="Ya, batalkan">
                            @csrf @method('DELETE')
                            <button class="btn btn-sm btn-link text-danger p-0 text-decoration-none">Batalkan</button>
                        </form>
                    </div>
                @empty
                    <div class="text-muted small"><i class="bi bi-info-circle"></i> Belum ada off yang tercatat.</div>
                @endforelse
            </div>
        </div>
    </div>
</div>

{{-- Modal Ajukan Off --}}
<div class="modal fade" id="modalOff" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <form method="POST" action="{{ route('off.store') }}" class="modal-content"
              data-confirm="Anda tidak akan bisa dipilih sebagai peninjau selama rentang ini. Dokumen yang sedang Anda tinjau tetap menjadi tanggung jawab Anda."
              data-confirm-title="Ajukan off?" data-confirm-ok="Ya, ajukan">
            @csrf

            <div class="modal-header">
                <h5 class="modal-title h6 fw-bold mb-0"><i class="bi bi-calendar-plus"></i> Ajukan Off</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Tutup"></button>
            </div>

            <div class="modal-body">
                <label class="form-label small fw-semibold d-block">Jenis</label>
                <div class="d-flex flex-wrap gap-3 mb-3">
                    @foreach (\App\Models\UserOffDay::JENIS_LABELS as $nilai => $label)
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="jenis" value="{{ $nilai }}"
                                   id="jenis{{ $nilai }}" @checked(old('jenis', 'cuti') === $nilai) required>
                            <label class="form-check-label small" for="jenis{{ $nilai }}">{{ $label }}</label>
                        </div>
                    @endforeach
                </div>

                <div class="row g-2 mb-3">
                    <div class="col-6">
                        <label for="offMulai" class="form-label small fw-semibold">Mulai</label>
                        {{-- Widget tanggal peramban, bukan ketik manual (CLAUDE.md §7). --}}
                        <input type="date" id="offMulai" name="mulai" class="form-control @error('mulai') is-invalid @enderror"
                               value="{{ old('mulai', now()->toDateString()) }}" min="{{ now()->toDateString() }}" required>
                        @error('mulai')<div class="invalid-feedback d-block">{{ $message }}</div>@enderror
                    </div>
                    <div class="col-6">
                        <label for="offSampai" class="form-label small fw-semibold">Sampai</label>
                        <input type="date" id="offSampai" name="sampai" class="form-control @error('sampai') is-invalid @enderror"
                               value="{{ old('sampai', now()->toDateString()) }}" min="{{ now()->toDateString() }}"
                               max="{{ now()->addDays(60)->toDateString() }}" required>
                        @error('sampai')<div class="invalid-feedback d-block">{{ $message }}</div>@enderror
                    </div>
                </div>

                <label for="offCatatan" class="form-label small fw-semibold">Catatan (opsional)</label>
                <input type="text" id="offCatatan" name="catatan" maxlength="255" class="form-control"
                       placeholder="mis. cuti tahunan" value="{{ old('catatan') }}">

                <div class="alert alert-light border small mt-3 mb-0 py-2">
                    <i class="bi bi-info-circle"></i> Anda tidak akan muncul sebagai peninjau yang bisa dipilih selama
                    rentang ini. Dokumen yang <strong>sedang</strong> Anda tinjau tetap menjadi tanggung jawab Anda —
                    pembuatnya akan diberi tahu.
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-sm btn-light" data-bs-dismiss="modal">Batal</button>
                <button class="btn btn-sm btn-primary"><i class="bi bi-calendar-plus"></i> Ajukan Off</button>
            </div>
        </form>
    </div>
</div>

@push('scripts')
    <script>
        // Klik tanggal di kalender → modal terbuka dengan tanggal itu terisi.
        // Kalendernya berhenti jadi papan-baca dan menjadi pintu masuk: orang
        // yang melihat "minggu depan saya libur" bisa langsung menekan harinya.
        document.addEventListener('click', function (e) {
            const sel = e.target.closest('.pp-kal-sel');
            if (!sel) return;

            const tgl = sel.dataset.tanggal;
            const mulai = document.getElementById('offMulai');
            const sampai = document.getElementById('offSampai');
            if (!tgl || !mulai || !sampai) return;

            mulai.value = tgl;
            // Sampai ikut disamakan supaya off sehari — kasus paling sering —
            // langsung sah tanpa menyentuh kolom kedua.
            sampai.value = tgl;
            bootstrap.Modal.getOrCreateInstance(document.getElementById('modalOff')).show();
        });
    </script>
@endpush

{{-- Validasi gagal → halaman dimuat ulang dan modalnya tertutup, sehingga pesan
     kesalahan tak pernah terbaca. Modalnya dibuka lagi (isian dipulihkan old()). --}}
@if ($errors->hasAny(['jenis', 'mulai', 'sampai', 'catatan']))
    @push('scripts')
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                new bootstrap.Modal(document.getElementById('modalOff')).show();
            });
        </script>
    @endpush
@endif
