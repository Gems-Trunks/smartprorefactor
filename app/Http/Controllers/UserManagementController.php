<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreUserRequest;
use App\Models\Department;
use App\Models\User;
use App\Services\AuditService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

/**
 * Admin IT user management (roadmap Task 1.6). Admin lists all users and
 * creates staff accounts (GL / Section Head / Pimpinan / User / Admin) with a
 * role and department. All actions are audited (D11).
 *
 * Route-level authorization: can:user.manage.
 */
class UserManagementController extends Controller
{
    public function __construct(private readonly AuditService $audit) {}

    public function index(Request $request)
    {
        $query = User::with('department', 'roles');

        if ($search = $request->input('q')) {
            $query->where(fn ($q) => $q
                ->where('name', 'like', "%{$search}%")
                ->orWhere('nrp', 'like', "%{$search}%")
                ->orWhere('email', 'like', "%{$search}%"));
        }

        if ($dept = $request->input('department_id')) {
            $query->where('department_id', $dept);
        }

        return view('users.index', [
            'users' => $query->latest()->paginate(15)->withQueryString(),
            'departments' => Department::orderBy('code')->get(),
            'filters' => $request->only('q', 'department_id'),
            // Akun Management Development ditampilkan pada bagian TERSENDIRI.
            // Sifatnya beda dari akun lain: BERSAMA (dipakai siapa pun di
            // departemen itu), tak dipilih lewat dropdown mana pun, dan punya
            // saklar khusus. Menyelipkannya di tabel biasa membuat sifat itu
            // tak terlihat, padahal justru itu yang perlu diketahui pengelola.
            'akunMd' => User::peninjauMd()->with('department')->orderBy('nrp')->get(),
        ]);
    }

    /**
     * Konfigurasi akun Management Development.
     *
     * Satu pintu untuk tiga aksi supaya semuanya tercatat audit dengan pola yang
     * sama — dan supaya menambah saklar baru kelak tak menuntut rute baru.
     */
    public function updateMd(Request $request, User $user): RedirectResponse
    {
        abort_unless(
            $user->hasRole(\Database\Seeders\RolePermissionSeeder::ROLE_MD),
            403,
            'Akun ini bukan akun Management Development.'
        );

        $data = $request->validate([
            'aksi' => ['required', 'in:ai,status,reset_sandi'],
            'sandi_baru' => ['nullable', 'required_if:aksi,reset_sandi', 'string', 'min:8'],
        ], [
            'sandi_baru.required_if' => 'Kata sandi baru wajib diisi.',
            'sandi_baru.min' => 'Kata sandi minimal 8 karakter.',
        ]);

        return match ($data['aksi']) {
            'ai' => $this->saklarAi($user),
            'status' => $this->saklarStatus($user),
            'reset_sandi' => $this->resetSandi($user, $data['sandi_baru']),
        };
    }

    private function saklarAi(User $user): RedirectResponse
    {
        $user->update(['ai_review_enabled' => ! $user->ai_review_enabled]);
        $this->audit->log('user.md_ai_toggle', null, [
            'user' => $user->nrp,
            'ai_aktif' => (bool) $user->ai_review_enabled,
        ]);

        return back()->with('status', $user->ai_review_enabled
            ? 'Bantuan AI untuk peninjauan MD DIAKTIFKAN.'
            : 'Bantuan AI untuk peninjauan MD DIMATIKAN. Peninjauan tetap berjalan manual.');
    }

    private function saklarStatus(User $user): RedirectResponse
    {
        // Enum `users.status` hanya mengenal pending/active/rejected — `rejected`
        // dipakai sebagai "nonaktif", mengikuti konvensi toggleStatus() di atas.
        $user->update(['status' => $user->isActive() ? 'rejected' : 'active']);
        $this->audit->log('user.md_status_toggle', null, [
            'user' => $user->nrp,
            'status' => $user->status,
        ]);

        // Akun MD dinonaktifkan = SOP berhenti di tahap MD. Pengelola harus tahu
        // konsekuensinya saat itu juga, bukan setelah dokumen menumpuk.
        return back()->with('status', $user->isActive()
            ? 'Akun MD diaktifkan kembali.'
            : 'Akun MD dinonaktifkan. Dokumen SOP akan TERTAHAN di tahap MD sampai diaktifkan lagi.');
    }

    private function resetSandi(User $user, string $sandi): RedirectResponse
    {
        $user->update(['password' => Hash::make($sandi)]);
        $this->audit->log('user.md_reset_password', null, ['user' => $user->nrp]);

        // Sandi TIDAK pernah ikut dicatat audit maupun ditampilkan ulang.
        return back()->with('status', 'Kata sandi akun MD berhasil diganti. Sampaikan ke pemakainya lewat kanal aman.');
    }

    public function create()
    {
        return view('users.create', [
            'departments' => Department::orderBy('code')->get(),
            'roles' => StoreUserRequest::assignableRoles(),
        ]);
    }

    public function store(StoreUserRequest $request): RedirectResponse
    {
        // jabatan mirrors the chosen role, except Admin IT (not a document-flow jabatan).
        $jabatan = $request->role === \Database\Seeders\RolePermissionSeeder::ROLE_ADMIN
            ? null
            : $request->role;

        // Pimpinan tidak terikat departemen (v3.1 §3.1).
        $departmentId = $request->role === \Database\Seeders\RolePermissionSeeder::ROLE_PIMPINAN
            ? null
            : $request->department_id;

        $user = User::create([
            'name' => $request->name,
            'nrp' => $request->nrp,
            'jabatan' => $jabatan,
            'nomor_hp' => $request->nomor_hp,
            'email' => $request->email,
            'department_id' => $departmentId,
            'password' => Hash::make($request->password),
            'status' => 'active', // admin-created staff accounts are active immediately
        ]);

        $user->assignRole($request->role);

        $this->audit->log('user.create_staff', null, [
            'created_user_id' => $user->id,
            'role' => $request->role,
            'department_id' => $user->department_id,
        ]);

        return redirect()->route('users.index')
            ->with('status', "Akun {$user->name} ({$request->role}) berhasil dibuat.");
    }

    /** Toggle active/rejected status (soft deactivation). */
    public function toggleStatus(Request $request, User $user): RedirectResponse
    {
        abort_if($user->id === $request->user()->id, 403, 'Tidak dapat mengubah status akun sendiri.');

        $new = $user->status === 'active' ? 'rejected' : 'active';
        $user->update(['status' => $new]);

        $this->audit->log('user.toggle_status', null, ['user_id' => $user->id, 'status' => $new]);

        return back()->with('status', "Status {$user->name} diubah menjadi {$new}.");
    }
}
