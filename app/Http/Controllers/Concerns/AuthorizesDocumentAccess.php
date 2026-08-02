<?php

namespace App\Http\Controllers\Concerns;

use App\Models\Document;
use Illuminate\Http\Request;

/**
 * Pemeriksaan akses dokumen yang dipakai BERSAMA oleh controller dokumen.
 *
 * Dulu keduanya `private` di DocumentController; setelah controller dipecah,
 * beberapa controller membutuhkannya. Dijadikan trait — bukan disalin — agar
 * aturannya tetap SATU, sehingga mustahil dua controller memakai aturan akses
 * yang berbeda.
 */
trait AuthorizesDocumentAccess
{
    /** Strict per-department visibility (D12). */
    private function authorizeView(Request $request, Document $document): void
    {
        $user = $request->user();

        $allowed = $user->can('document.view_all')
            || $document->created_by === $user->id
            || $document->department_id === $user->department_id;

        abort_unless($allowed, 403, 'Anda tidak memiliki akses ke dokumen ini.');
    }

    private function isEditable(Document $document, Request $request): bool
    {
        $user = $request->user();

        // Hanya pihak yang boleh MEMBUAT/menyunting dokumen (GL/Admin). Non-Staff
        // read-only tak bisa menyunting draft lama miliknya (Fase B).
        if (! $user->can('document.create')) {
            return false;
        }

        $ownerOrAdmin = $document->created_by === $user->id || $user->can('document.view_all');

        // draft = normal editing; rejected = directed revision (Tipe A, §3.3).
        return $ownerOrAdmin && in_array($document->status, ['draft', 'rejected', 'needs_revision'], true);
    }

}
