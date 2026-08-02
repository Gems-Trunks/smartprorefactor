<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Document;
use App\Services\Print\PdfRenderer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/**
 * Menyajikan PDF dokumen ke aplikasi mobile.
 *
 * SmartPro TIDAK menyimpan PDF sebagai berkas — ia digenerate DomPDF setiap
 * kali diminta. Aplikasi mobile mengunduh byte-nya lalu merender sendiri dengan
 * `flutter_pdfview`; tidak ada browser yang terlibat.
 *
 * Mesin cetaknya SENGAJA dipakai ulang lewat {@see PdfRenderer} — sama persis
 * dengan yang dipakai sisi web. Menyalin logika cetak ke sini akan membuat PDF
 * mobile bisa berbeda dari PDF web, dan PrintLayoutTest tak akan menangkapnya.
 */
class DocumentFileController extends Controller
{
    /**
     * Folder singgahan PDF (di dalam storage/app, TIDAK bisa diakses publik).
     *
     * Sengaja BERKAS, bukan Cache::remember. Cache project ini memakai driver
     * `database`, dan kolom `cache.value` bertipe TEXT — batasnya 64 KB,
     * sedangkan satu PDF di sini 1,5 MB. Ditambah biner PDF memuat byte yang
     * tak sah sebagai UTF-8, sehingga INSERT-nya gagal total. Blob biner
     * memang tempatnya di berkas.
     */
    private const FOLDER_SINGGAHAN = 'pdf-singgahan';

    public function __construct(private readonly PdfRenderer $pdf) {}

    /**
     * Rute: GET /api/files/{jenis}/{berkas}
     *
     * Bentuk jalurnya mengikuti cara aplikasi mobile menyusun URL
     * (`{publicUrl}/{jenis}/{berkas}`). `{jenis}` hanya hiasan agar jalurnya
     * terbaca; yang menentukan dokumen adalah angka pada nama berkas.
     */
    public function show(Request $request, string $jenis, string $berkas)
    {
        $id = (int) pathinfo($berkas, PATHINFO_FILENAME);

        $document = Document::with(['type', 'department'])->findOrFail($id);

        // Hanya dokumen BERLAKU yang boleh diunduh lewat mobile.
        abort_unless(in_array($document->status, ['published', 'sedang_direvisi'], true), 404);

        // Nama singgahan memuat updated_at: begitu dokumennya berubah (mis.
        // disahkan ulang setelah revisi), namanya ikut berubah sehingga PDF
        // lama otomatis ditinggalkan — mustahil menyajikan versi basi.
        $jalur = sprintf(
            '%s/%d-%s.pdf',
            self::FOLDER_SINGGAHAN,
            $document->id,
            $document->updated_at?->timestamp ?? 0
        );

        $disk = Storage::disk('local');

        if (! $disk->exists($jalur)) {
            // output() HANYA SEKALI per objek Dompdf — memanggilnya dua kali
            // merusak subset font (HANDOVER-SESI-BARU §7).
            $disk->put($jalur, $this->pdf->render($document)->output());
        }

        return response()->file($disk->path($jalur), [
            'Content-Type' => 'application/pdf',
            'Content-Disposition' => 'inline; filename="'.$document->doc_number.'.pdf"',
        ]);
    }
}
