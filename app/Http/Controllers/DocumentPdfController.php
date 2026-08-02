<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Concerns\AuthorizesDocumentAccess;
use App\Models\Document;
use App\Services\Print\PdfRenderer;
use Illuminate\Http\Request;

/**
 * Keluaran cetak dokumen: PDF (DomPDF) dan pratinjau 1:1 di layar.
 *
 * Keduanya membaca template & orientasi dari SUMBER YANG SAMA (schema jenis
 * dokumen lewat PdfRenderer), sehingga pratinjau mustahil berbeda orientasi
 * atau tata letak dengan PDF-nya.
 */
class DocumentPdfController extends Controller
{
    use AuthorizesDocumentAccess;

    public function __construct(private readonly PdfRenderer $pdf) {}

    /** PDF cetak — inline di tab baru. */
    public function pdf(Request $request, Document $document)
    {
        $this->authorizeView($request, $document);

        $dompdf = $this->pdf->render($document);

        return response($dompdf->output(), 200, [
            'Content-Type' => 'application/pdf',
            'Content-Disposition' => 'inline; filename="'.$document->doc_number.'.pdf"',
        ]);
    }

    /**
     * Pratinjau 1:1 (HTML) di panel kanan wizard.
     *
     * $screen = true → margin @page diabaikan browser; body diberi padding +
     * lebar kertas sesuai orientasi schema.
     */
    public function preview(Request $request, Document $document)
    {
        $this->authorizeView($request, $document);

        return view($this->pdf->viewName($document), $this->pdf->viewData($document, screen: true));
    }
}
