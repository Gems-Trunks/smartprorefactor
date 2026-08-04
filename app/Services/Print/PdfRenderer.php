<?php

namespace App\Services\Print;

use App\Models\Document;
use App\Services\ActivityPrintLayout;
use App\Services\JsaPrintLayout;
use App\Services\SchemaService;
use Barryvdh\DomPDF\Facade\Pdf;
use Dompdf\Dompdf;

/**
 * Mesin cetak PDF — dipindahkan UTUH dari DocumentController agar controller
 * tetap tipis dan tata letak cetak punya rumah sendiri.
 *
 * ============================ PERINGATAN ============================
 * SELURUH konstanta di kelas ini hasil PENGUKURAN stream PDF nyata, bukan
 * hasil penalaran: koordinat stamp, penanda halaman, dan urutan render
 * 2-fase. Mengubahnya "supaya lebih rapi" akan MERUSAK cetakan, dan tak
 * ada cara menurunkannya ulang selain mengukur dari nol.
 * Rujukan: docs/JSA-CETAK-KONFIGURASI.md dan docs/HANDOVER-SESI-BARU.md.
 *
 * Aturan mutlak: `output()` dipanggil **SEKALI** per objek Dompdf. Memanggil
 * lebih dari sekali MERUSAK subset font (glyph jadi simbol aneh) dan test
 * berbasis teks TIDAK menangkapnya — string literalnya tetap benar, yang
 * rusak glyph-nya. Karena itu render probe selalu objek TERPISAH dari final.
 * ====================================================================
 */
class PdfRenderer
{
    /**
     * Render PDF siap unduh, lengkap dengan stamp nomor halaman.
     *
     * Dipakai bersama oleh unduhan pengguna DAN test tata letak, sehingga
     * yang diuji benar-benar berkas yang sama dengan yang diterima pengguna.
     */
    public function render(Document $document): Dompdf
    {
        $data = $this->viewData($document);
        $view = $this->viewName($document);

        // JSA: mesin paginasi 2-fase (mengulang header Langkah/Bahaya di halaman
        // lanjutan + menutup border per-halaman spt docs/JSA new.docx). Jenis lain
        // (SOP/IK/SP) tetap 1-lintasan.
        if ($view === 'documents.print.render-jsa') {
            return $this->renderJsaPaginated($data, $view);
        }

        return $this->renderStandardPaginated($data, $view);
    }

    /** Template cetak jenis dokumen (sumber tunggal utk PDF & preview layar). */
    public function viewName(Document $document): string
    {
        return SchemaService::for($document->type)->raw()['print_view'] ?? 'documents.print.render';
    }

    /**
     * Data untuk template cetak/preview. Gambar (logo + lampiran) ditanam sebagai
     * data URI base64 supaya tampil baik di DomPDF maupun di browser.
     */
    public function viewData(Document $document, bool $screen = false): array
    {
        // Departemen penandatangan ikut dimuat: kolom JABATAN halaman pengesahan
        // & blok TTD JSA mencetak "Group Leader (ICTMD)" → tanpa ini, tiap baris
        // memicu query sendiri (dan JSA dirender berkali-kali oleh mesin 2-fase).
        $document->load('creator.department', 'reviewer.department', 'approver.department', 'contents', 'reviews');

        $schema = SchemaService::for($document->type);

        $embed = function (?string $path) {
            if (! $path) {
                return null;
            }
            $full = storage_path('app/public/'.$path);

            return is_file($full)
                ? 'data:'.mime_content_type($full).';base64,'.base64_encode(file_get_contents($full))
                : null;
        };

        return [
            'document' => $document,
            'schema' => $schema,
            'contentMap' => $document->contentMap(),
            'logo' => $this->logoDataUri(),
            'stamp' => $this->approvalStampDataUri(),
            'embed' => $embed,
            'screen' => $screen,
            // Orientasi dibaca SEKALI dari schema; dipakai PDF (setPaper) maupun
            // preview (lebar kertas di layar) → tak mungkin beda.
            'orientation' => ($schema->raw()['orientation'] ?? 'portrait') === 'landscape' ? 'landscape' : 'portrait',
        ];
    }

    /**
     * Render SOP/SP/IK dgn paginasi 2-fase pada tabel AKTIVITAS. Tanpa ini, grup
     * aktivitas yang terpotong antar halaman membuat (a) sel PIC rowspan RUSAK
     * (PIC hilang di halaman lanjutan) dan (b) border tabel MENGGANTUNG (tepi
     * bawah halaman tak tertutup) — krn kelas "sel gabungan" membuang border.
     *   1) Render PROBE "datar" (tanpa rowspan/kelas border) → ukur baris awal
     *      tiap halaman lewat anchor 1pt [[Ai]].
     *   2) plan() men-scope rowspan PIC & kelas border PER HALAMAN, lalu render
     *      ulang → tepi selalu tertutup & PIC diulang di halaman lanjutan.
     * Bila tak ada aktivitas / anchor tak terbaca → fallback 1-lintasan.
     */
    private function renderStandardPaginated(array $data, string $view): Dompdf
    {
        [$aktKey, $autoNumber] = $this->activitySection($data['schema']);

        $flat = $aktKey !== null
            ? ActivityPrintLayout::flatten((array) ($data['contentMap'][$aktKey] ?? []), $autoNumber)
            : [];

        $starts = [];
        $usePlan = false;
        if ($flat !== []) {
            $usePlan = true;
            $probeRows = ActivityPrintLayout::plan($flat, []);
            // Kop berulang tiap halaman memuat "Dokumen" (No. Dokumen) → penanda halaman.
            $measured = $this->measureRowPageStarts(
                $this->renderStandardOnce($view, $data, $aktKey, $probeRows, true), 'Dokumen', 'A'
            );
            if ($measured === null) {
                $usePlan = false;
            } else {
                $starts = $measured;
            }
        }

        $finalData = $usePlan
            ? array_merge($data, [
                'aktRows' => [$aktKey => ActivityPrintLayout::plan($flat, $starts)],
                'probeFlat' => false,
            ])
            : $data;

        $dompdf = Pdf::loadView($view, $finalData)
            ->setPaper('a4', $data['orientation'])
            ->getDomPDF();
        $dompdf->render();
        $this->stampPageNumbers($dompdf, $data['orientation']);

        return $dompdf;
    }

    /** Satu render SOP/SP/IK dgn baris aktivitas ter-plan (probe = tata letak datar). */
    private function renderStandardOnce(string $view, array $data, ?string $aktKey, array $rows, bool $probeFlat = false): Dompdf
    {
        $dompdf = Pdf::loadView($view, array_merge($data, [
            'aktRows' => [$aktKey => $rows],
            'probeFlat' => $probeFlat,
        ]))->setPaper('a4', $data['orientation'])->getDomPDF();
        $dompdf->render();

        return $dompdf;
    }

    /**
     * Section "aktivitas" = repeatable_group yang punya field PIC (SOP/SP: bab V,
     * IK: bab I). Mengembalikan [key, auto_number] atau [null, ''].
     */
    private function activitySection(SchemaService $schema): array
    {
        foreach ($schema->allSections() as $section) {
            if (($section['type'] ?? '') !== 'repeatable_group') {
                continue;
            }
            $fields = collect($section['group_fields'] ?? $section['fields'] ?? []);
            if ($fields->contains('key', 'pic')) {
                return [$section['key'], $section['auto_number'] ?? ''];
            }
        }

        return [null, ''];
    }

    /**
     * Render JSA dgn paginasi 2-fase — ISI HALAMAN PENUH (v12).
     *
     * rowspan TAK BISA melintasi halaman di DomPDF (sel Langkah/Bahaya jadi KOSONG
     * di lanjutan) → kita scope PER HALAMAN + page-break DIPAKSA agar DomPDF
     * memotong PERSIS di titik yg di-scope. Titik itu dicari agar halaman TERISI PENUH:
     *   FASE A — KANDIDAT: render ALIRAN ALAMI rowspan NYATA tanpa paksa
     *     (forceBreaks=false). DomPDF mengisi & memecah grup sendiri → titik potong
     *     alami = fill points. Bisa BEROSILASI ±1 baris → kumpulkan semua kandidat.
     *   FASE B — PILIH: kandidat dgn potongan PALING SEDIKIT yang STABIL saat
     *     DIPAKSA (forced-measured == kandidat) → scope PERSIS cocok dgn potongan
     *     DomPDF: tak meluber, tak ada sel Langkah/Bahaya kosong.
     *
     * Penanda halaman = HEADER TABEL "Uraian" (berulang via thead); BUKAN
     * "FORMULIR" (kop hanya halaman 1) — salah pilih membuat halaman lanjutan tak
     * terdeteksi dan pengulangan Langkah/Bahaya GAGAL DIAM-DIAM.
     * Anchor tak terbaca → fallback 1-lintasan (tak pernah lebih buruk).
     */
    private function renderJsaPaginated(array $data, string $view): Dompdf
    {
        $analisa = is_array($data['contentMap']['analisa'] ?? null) ? $data['contentMap']['analisa'] : [];
        $flat = JsaPrintLayout::flatten($analisa);

        $starts = [];
        $usePlan = false;
        if ($flat !== []) {
            $cands = [];
            $probe = [];
            for ($iter = 0; $iter < 4; $iter++) {
                $m = $this->measureRowPageStarts(
                    $this->renderJsaOnce($view, $data, JsaPrintLayout::plan($flat, $probe), false, false), 'Uraian'
                );
                if ($m === null) {
                    break;
                }
                $cands[implode(',', $m)] = $m;
                if ($m === $probe) {
                    break;   // konvergen
                }
                $probe = $m;
            }

            $list = array_values($cands);
            usort($list, fn ($a, $b) => count($a) <=> count($b));
            foreach ($list as $cand) {
                $m = $this->measureRowPageStarts(
                    $this->renderJsaOnce($view, $data, JsaPrintLayout::plan($flat, $cand), false, true), 'Uraian'
                );
                if ($m === $cand) {
                    $starts = $cand;
                    $usePlan = true;
                    break;
                }
            }
        }

        $finalData = $usePlan
            ? array_merge($data, [
                'analisaRows' => JsaPrintLayout::plan($flat, $starts),
                'probeFlat' => false,
                'forceBreaks' => true,   // FINAL: paksa potong di titik konvergen
            ])
            : $data;
        $dompdf = Pdf::loadView($view, $finalData)
            ->setPaper('a4', $data['orientation'])
            ->getDomPDF();
        $dompdf->render();

        // Kop JSA SELALU hanya di halaman 1: formulir JSA tidak memakai lembar
        // CATATAN REVISI di halaman depan (permintaan pemilik), jadi halaman 1
        // selalu body JSA — baik dokumen baru maupun hasil revisi.
        $this->stampPageNumbers($dompdf, $data['orientation'], [1]);

        return $dompdf;
    }

    /**
     * Satu render JSA dgn baris ter-plan. $probeFlat=true → tata letak DATAR
     * (tanpa rowspan) khusus pengukuran Fase 1.
     */
    private function renderJsaOnce(string $view, array $data, array $rows, bool $probeFlat = false, bool $forceBreaks = true): Dompdf
    {
        $dompdf = Pdf::loadView($view, array_merge($data, ['analisaRows' => $rows, 'probeFlat' => $probeFlat, 'forceBreaks' => $forceBreaks]))
            ->setPaper('a4', $data['orientation'])
            ->getDomPDF();
        $dompdf->render();

        return $dompdf;
    }

    /**
     * Ukur, dari anchor 1pt "[[Ri]]" pada stream PDF, indeks baris yang MEMULAI
     * tiap halaman (≥ halaman 2) — dipakai sbg $pageStarts untuk plan(). Halaman
     * dikenali dari penanda teks yang berulang tiap halaman. Mengembalikan null
     * bila tak ada anchor terbaca (→ fallback 1-lintasan).
     *
     * @return int[]|null indeks baris awal-halaman, menaik.
     */
    private function measureRowPageStarts(Dompdf $dompdf, string $pageMarker = 'FORMULIR', string $anchorPrefix = 'R'): ?array
    {
        preg_match_all('/stream\r?\n(.*?)\r?\nendstream/s', $dompdf->output(), $sm);

        $pageNo = 0;
        $rowPage = [];
        foreach ($sm[1] as $s) {
            $c = @gzuncompress($s);
            if ($c === false) {
                $c = @gzinflate($s);
            }
            if ($c === false) {
                $c = $s;
            }
            // Baca teks: ambil literal (...), buang null (DomPDF menulis UTF-16BE).
            preg_match_all('/\((?:\\\\.|[^\\\\()])*\)/s', $c, $lit);
            $txt = '';
            foreach ($lit[0] as $l) {
                $inner = preg_replace('/\\\\([()\\\\])/', '$1', substr($l, 1, -1));
                $txt .= str_replace("\x00", '', $inner);
            }
            if (! str_contains($txt, $pageMarker)) {   // hanya stream halaman nyata
                continue;
            }
            $pageNo++;
            if (preg_match_all('/\[\['.preg_quote($anchorPrefix, '/').'(\d+)\]\]/', $txt, $mm)) {
                foreach ($mm[1] as $idx) {
                    $idx = (int) $idx;
                    if (! isset($rowPage[$idx])) {
                        $rowPage[$idx] = $pageNo;
                    }
                }
            }
        }

        if ($rowPage === []) {
            return null;
        }

        ksort($rowPage);
        $starts = [];
        $prevPage = 1;
        foreach ($rowPage as $idx => $pg) {
            if ($pg > $prevPage) {
                $starts[] = $idx;
                $prevPage = $pg;
            }
        }

        return $starts;
    }

    /**
     * Stamp "Halaman X dari Y" ke sel Halaman pada kop. Sel dibiarkan KOSONG di
     * HTML; nilainya hanya bisa dihitung DomPDF usai render.
     *
     * KOORDINAT DIKALIBRASI terhadap posisi teks kop pada stream PDF nyata —
     * berubah bila CSS kop (tinggi baris/rasio kolom) diubah. JANGAN diutak-atik
     * tanpa mengukur ulang.
     */
    private function stampPageNumbers(Dompdf $dompdf, string $orientation, array $kopPages = [1]): void
    {
        $canvas = $dompdf->getCanvas();
        $font = $dompdf->getFontMetrics()->getFont('DejaVu Sans');

        if ($orientation === 'landscape') {
            // JSA: kop HANYA di halaman 1. `page_text()` menulis di SEMUA halaman,
            // jadi dipakai `page_script()` yang tahu nomor halaman → stamp hanya di
            // $kopPages. Halaman analisa lanjutan tanpa kop = tanpa nomor.
            $canvas->page_script(function (int $pageNumber, int $pageCount, $pdf) use ($font, $kopPages) {
                if (! in_array($pageNumber, $kopPages, true)) {
                    return;
                }
                $pdf->text(711.0, 59.0, "{$pageNumber} dari {$pageCount}", $font, 7.5, [0, 0, 0]);
            });

            return;
        }

        // SOP/IK/SP: kop berulang tiap halaman (position:fixed) → satu koordinat
        // berlaku untuk semua halaman.
        $canvas->page_text(392.8, 94.5, 'Halaman: {PAGE_NUM} dari {PAGE_COUNT}', $font, 8, [0, 0, 0]);
    }

    /**
     * Logo kop: memakai versi kecil yang di-cache — DomPDF merender ulang gambar
     * tiap halaman, jadi logo asli 285KB terasa berat. Versi ~170px jauh ringan.
     */
    private function logoDataUri(): ?string
    {
        $src = public_path('images/logo-ppa.png');
        if (! is_file($src)) {
            return null;
        }

        $cache = public_path('images/logo-ppa-pdf.png');
        if (function_exists('imagecreatefrompng') && (! is_file($cache) || filemtime($cache) < filemtime($src))) {
            $img = @imagecreatefrompng($src);
            if ($img) {
                $small = imagescale($img, 170);
                imagesavealpha($small, true);
                imagepng($small, $cache, 8);
                imagedestroy($img);
                imagedestroy($small);
            }
        }

        $use = is_file($cache) ? $cache : $src;

        return 'data:image/png;base64,'.base64_encode(file_get_contents($use));
    }

    /**
     * Cap APPROVED — memakai berkas public/images/approve-stamp.png APA ADANYA,
     * TANPA diproses GD sama sekali (permintaan tegas pemilik: "STEMPEL APPROVAL
     * JANGAN DI EDIT"). Untuk mengubah tampilan/kemiringan stempel, ganti
     * berkasnya — bukan kodenya.
     */
    private function approvalStampDataUri(): ?string
    {
        foreach (['images/approve-stamp.png', 'images/approve.png'] as $rel) {
            $path = public_path($rel);
            if (is_file($path)) {
                return 'data:image/png;base64,'.base64_encode(file_get_contents($path));
            }
        }

        return null;
    }
}
