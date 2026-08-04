<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\DocumentResource;
use App\Models\Department;
use App\Models\Document;
use App\Models\DocumentType;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Daftar & detail dokumen BERLAKU untuk aplikasi mobile.
 *
 * Satu rute untuk SEMUA jenis dan departemen (schema-driven, CLAUDE.md §7) —
 * bukan `sopShe`/`ikCoe` seperti aplikasi lama. Menambah jenis dokumen baru
 * kelak (memo, MSDS, instruksi KTT, …) TIDAK menambah rute di sini.
 *
 * Yang ditampilkan HANYA dokumen berstatus `published`. Mobile adalah kanal
 * BACA untuk orang lapangan; draft, dokumen dalam peninjauan, dan yang sudah
 * tidak berlaku tak boleh bocor ke sana.
 */
class DocumentApiController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'type' => ['nullable', 'string', 'max:20'],
            'department' => ['nullable', 'string', 'max:20'],
            'q' => ['nullable', 'string', 'max:100'],
        ]);

        // scopeBerlaku() = sumber tunggal definisi "Berlaku", dipakai bersama
        // halaman web "Dokumen Berlaku" agar mobile & web mustahil berbeda isi.
        $query = Document::query()
            ->with(['type', 'department'])
            ->berlaku();

        if ($kode = ($data['type'] ?? null)) {
            $typeId = DocumentType::where('code', strtoupper($kode))->value('id');

            // Jenis tak dikenal → daftar KOSONG, bukan seluruh dokumen.
            // Tanpa penjagaan ini, salah ketik `?type=SOPP` justru membocorkan
            // dokumen seluruh jenis.
            $query->where('document_type_id', $typeId ?? 0);
        }

        if ($kode = ($data['department'] ?? null)) {
            $deptId = Department::where('code', strtoupper($kode))->value('id');
            $query->where('department_id', $deptId ?? 0);
        }

        if ($cari = ($data['q'] ?? null)) {
            $query->where(function ($w) use ($cari) {
                $w->where('title', 'like', '%'.$cari.'%')
                    ->orWhere('doc_number', 'like', '%'.$cari.'%');
            });
        }

        $dokumen = $query->orderBy('doc_number')->get();

        // Dibungkus `data` karena itulah yang dibaca layar mobile
        // (`decoded['data']`).
        return response()->json([
            'data' => DocumentResource::collection($dokumen)->resolve(),
        ]);
    }

    public function show(Document $document): JsonResponse
    {
        // Dokumen belum/tidak berlaku tak boleh terbaca lewat mobile.
        abort_unless(in_array($document->status, ['published', 'sedang_direvisi'], true), 404);

        return response()->json([
            'data' => (new DocumentResource($document->load(['type', 'department'])))->resolve(),
        ]);
    }
}
