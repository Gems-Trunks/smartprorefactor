<?php

namespace App\Http\Controllers;

use App\Models\Department;
use App\Models\Document;
use App\Models\DocumentType;
use App\Models\User;
use Illuminate\Http\Request;

/**
 * "Status Dokumen Staff" — pantauan READ-ONLY (PRD v3.1 §3.3).
 *
 * GL/SH/DH memantau dokumen di departemennya sendiri; PJO & Admin lintas 7
 * departemen. Tanpa hak sunting/kirim/hapus — murni melihat.
 */
class DocumentStaffStatusController extends Controller
{
    /**
     * "Status Dokumen Staff" — read-only (v3.1 §3.3). GL & Section Head melihat
     * status dokumen STAFF di departemennya. Tanpa hak edit/kirim/hapus.
     */
    public function staffStatus(Request $request)
    {
        $user = $request->user();
        $canAll = $user->can('document.view_all');
        abort_unless(
            $canAll || in_array($user->jabatan, [User::JABATAN_GROUP_LEADER, User::JABATAN_SECTION_HEAD, User::JABATAN_DEPARTEMEN_HEAD], true),
            403
        );

        // PJO/Admin: pilih departemen (submenu 7 dept, v2 2e); GL/SH/DH: dept sendiri (2d).
        $deptId = $canAll ? ($request->input('department_id') ?: null) : $user->department_id;

        $query = Document::with('type', 'department', 'creator')
            ->when($deptId, fn ($q) => $q->where('department_id', $deptId))
            ->when($request->filled('type'), fn ($q) => $q->whereHas('type', fn ($t) => $t->where('code', strtoupper($request->type))))
            ->when($request->filled('status'), fn ($q) => $q->where('status', $request->status))
            ->when($request->filled('q'), fn ($q) => $q->where(fn ($w) => $w->where('doc_number', 'like', "%{$request->q}%")->orWhere('title', 'like', "%{$request->q}%")))
            ->latest();

        return view('documents.staff-status', [
            'documents' => $query->paginate(15)->withQueryString(),
            'filters' => $request->only('q', 'status', 'type', 'department_id'),
            'types' => \App\Models\DocumentType::orderBy('code')->pluck('code'),
            'departments' => $canAll ? Department::orderBy('code')->get() : collect(),
            'canAll' => $canAll,
            'selectedDept' => $deptId ? Department::find($deptId) : null,
        ]);
    }

}
