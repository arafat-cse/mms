<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\User;
use App\Services\FamilyProvisioner;
use App\Support\TempPassword;
use Illuminate\Contracts\View\View;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Company logins (super admin only; the company-area guard refuses admins here).
 * The super admin adds admins, switches them off or gives a new temporary password.
 * Super admin rows are read-only: they are managed with the console command.
 */
class CompanyLoginController extends Controller
{
    public function __construct(private readonly FamilyProvisioner $provisioner) {}

    public function index(): View
    {
        return view('admin.logins.index', [
            'logins' => User::query()
                ->whereIn('role', [User::ROLE_SUPER_ADMIN, User::ROLE_ADMIN])
                ->orderByRaw("role = 'super_admin' desc")
                ->orderBy('name')
                ->get(),
        ]);
    }

    public function create(): View
    {
        return view('admin.logins.create', ['suggestedPassword' => TempPassword::generate()]);
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'email' => ['required', 'email', 'max:150', Rule::unique('users', 'email')],
            'password' => ['nullable', 'string', 'min:8', 'max:100'],
        ], [
            'email.unique' => 'This email already has a login.',
        ]);

        $password = $data['password'] ?? null ?: TempPassword::generate();

        $user = User::query()->create([
            'name' => $data['name'],
            'email' => strtolower($data['email']),
            'password' => $password,
            'role' => User::ROLE_ADMIN,
            'family_id' => null,
            'active' => true,
            'must_change_password' => true,
        ]);

        ActivityLog::record('company.admin_created', ['email' => $user->email]);

        return redirect()
            ->route('admin.logins.index')
            ->with('success', "{$user->name} can now log in as an admin.")
            ->with('credentials', $this->credentials($user, $password));
    }

    public function toggle(User $user): RedirectResponse
    {
        $this->ensureAdmin($user);

        $user->update(['active' => ! $user->active]);

        if (! $user->active) {
            $this->provisioner->forgetSessions($user);
        }

        ActivityLog::record($user->active ? 'company.admin_enabled' : 'company.admin_disabled', ['email' => $user->email]);

        return back()->with('success', $user->active
            ? "{$user->name} can log in again."
            : "{$user->name}'s login is switched off. They are logged out and cannot log in.");
    }

    public function resetPassword(User $user): RedirectResponse
    {
        $this->ensureAdmin($user);

        $password = $this->provisioner->resetPassword($user);

        return redirect()
            ->route('admin.logins.index')
            ->with('success', "New temporary password made for {$user->name}.")
            ->with('credentials', $this->credentials($user, $password));
    }

    /**
     * Only admin logins can be changed here. Super admin and family logins are refused.
     */
    private function ensureAdmin(User $user): void
    {
        abort_unless($user->isAdmin(), 403, 'Only admin logins can be changed here.');
    }

    /**
     * @return array<string, string>
     */
    private function credentials(User $user, string $password): array
    {
        return [
            'family' => 'SmartMMS company',
            'name' => $user->name,
            'email' => $user->email,
            'password' => $password,
            'login_url' => route('admin.login'),
            'intro' => 'Here is your SmartMMS company admin login.',
        ];
    }
}
