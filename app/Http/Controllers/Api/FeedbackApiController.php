<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\FeedbackResource;
use App\Models\Document;
use App\Models\DocumentFeedback;
use App\Services\DocumentFeedbackService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Masukan lapangan Non-Staff — sisi APLIKASI MOBILE (FITUR-BARU-v4 §3).
 *
 * Kembaran DocumentFeedbackController di web; keduanya memakai
 * DocumentFeedbackService yang sama, jadi mustahil ada dua daftar masukan.
 *
 * Pengirimnya diambil dari TOKEN, bukan dari badan permintaan. Aplikasi lama
 * mengirim `name`/`nrp`/`departemen` dari HP — artinya siapa pun bisa mengaku
 * sebagai orang lain hanya dengan menyunting badan permintaan.
 */
class FeedbackApiController extends Controller
{
    public function __construct(private readonly DocumentFeedbackService $feedback) {}

    /** Masukan yang PERNAH SAYA kirim, beserta status & balasannya. */
    public function index(Request $request): JsonResponse
    {
        $masukan = DocumentFeedback::with('document')
            ->where('user_id', $request->user()->id)
            ->latest()->get();

        return response()->json([
            'data' => FeedbackResource::collection($masukan)->resolve(),
        ]);
    }

    public function store(Request $request, Document $document): JsonResponse
    {
        abort_unless($document->bisaDiberiMasukanOleh($request->user()), 403,
            'Hanya Non-Staff yang dapat memberi masukan, atas dokumen Berlaku di departemennya.');

        $data = $request->validate([
            'isi' => ['required', 'string', 'max:2000'],
        ], [], ['isi' => 'isi masukan']);

        $masukan = $this->feedback->kirim($document, $request->user(), $data['isi']);

        return response()->json([
            'data' => (new FeedbackResource($masukan->load('document')))->resolve(),
        ], 201);
    }
}
