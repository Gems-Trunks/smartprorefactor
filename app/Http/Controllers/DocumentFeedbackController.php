<?php

namespace App\Http\Controllers;

use App\Models\Document;
use App\Models\DocumentFeedback;
use App\Notifications\DocumentNotification;
use App\Services\AuditService;
use App\Services\DocumentFeedbackService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/**
 * Masukan lapangan Non-Staff — sisi WEB (FITUR-BARU-v4 §3).
 *
 * Orang lapangan tak selalu memegang HP saat di kantor, jadi kanal mobile
 * (Api\FeedbackApiController) punya kembaran di web. Keduanya menulis ke tabel
 * `document_feedback` yang SAMA lewat DocumentFeedbackService — satu sumber
 * kebenaran, bukan dua daftar masukan yang harus disamakan manual.
 */
class DocumentFeedbackController extends Controller
{
    public function __construct(
        private readonly DocumentFeedbackService $feedback,
        private readonly AuditService $audit,
    ) {}

    /** Non-Staff mengirim masukan atas dokumen Berlaku di departemennya. */
    public function store(Request $request, Document $document): RedirectResponse
    {
        abort_unless($document->bisaDiberiMasukanOleh($request->user()), 403,
            'Hanya Non-Staff yang dapat memberi masukan, atas dokumen Berlaku di departemennya.');

        $data = $request->validate([
            'isi' => ['required', 'string', 'max:2000'],
        ], [], ['isi' => 'isi masukan']);

        $masukan = $this->feedback->kirim($document, $request->user(), $data['isi']);

        return back()->with('status', "Masukan {$masukan->feedback_number} terkirim ke SH/DH {$document->department->code}. Anda akan melihat balasannya di sini.");
    }

    /**
     * SH/DH menutup sebuah masukan tanpa revisi, disertai balasan.
     *
     * Masukan yang DIADOPSI tidak lewat sini — ia ditutup otomatis saat Ajukan
     * Revisi (DocumentRevisionController::requestRevision, §5).
     */
    public function respond(Request $request, DocumentFeedback $feedback): RedirectResponse
    {
        $user = $request->user();
        $document = $feedback->document;

        abort_unless($user->can('document.request_revision'), 403);

        // Batas DEPARTEMEN. Izin `document.request_revision` dipegang SEMUA SH/DH,
        // jadi tanpa penjagaan ini SH departemen A bisa membalas — dan MENUTUP —
        // masukan atas dokumen departemen B. PJO & Admin memang lintas 7 dept,
        // karena itu `document.view_all` dikecualikan.
        abort_unless(
            $user->can('document.view_all') || $document?->department_id === $user->department_id,
            403,
            'Masukan ini bukan atas dokumen departemen Anda.',
        );

        // Hanya yang BELUM ditindak. Form balasannya memang cuma dirender untuk
        // status ini, tapi kiriman POST langsung bisa menimpa `balasan` masukan
        // yang sudah `diadopsi` — merusak jejak "masukan ini memicu revisi mana".
        abort_unless(
            in_array($feedback->status, ['baru', 'dibaca'], true),
            403,
            'Masukan ini sudah ditindaklanjuti.',
        );

        $data = $request->validate([
            'balasan' => ['required', 'string', 'max:2000'],
        ], [], ['balasan' => 'balasan']);

        $feedback->update([
            'status' => 'ditolak',
            'balasan' => $data['balasan'],
            'replied_by' => $request->user()->id,
            'replied_at' => now(),
        ]);

        $this->audit->log('feedback.respond', $feedback->document_id, [
            'feedback_number' => $feedback->feedback_number,
        ]);

        $feedback->user?->notify(new DocumentNotification(
            $feedback->document,
            "Masukan Anda {$feedback->feedback_number} sudah dibalas.",
            'bi-reply',
            'documents.published',
        ));

        return back()->with('status', "Masukan {$feedback->feedback_number} dibalas dan ditutup.");
    }
}
