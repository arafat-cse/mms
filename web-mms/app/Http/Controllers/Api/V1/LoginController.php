<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Family\StoreRelativeLoginRequest;
use App\Http\Resources\V1\UserResource;
use App\Models\ActivityLog;
use App\Models\User;
use App\Services\FamilyProvisioner;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Family logins (owner only): list, make a login for the whole family or for one member, switch off/on,
 * new temporary password.
 * A switched-off login or a new password ends that person's app logins (see EnsureApiFamilyUser).
 */
class LoginController extends Controller
{
    public function __construct(private readonly FamilyProvisioner $provisioner)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', User::class);

        $logins = User::query()
            ->with('member')
            ->where('family_id', $request->user()->family_id)
            ->orderByRaw("role = 'family_owner' desc")
            ->orderBy('name')
            ->get();

        return response()->json($logins->map(fn (User $user) => UserResource::login($user))->values()->all());
    }

    public function store(StoreRelativeLoginRequest $request): JsonResponse
    {
        $this->authorize('create', User::class);

        $family = $request->user()->family;
        $result = $this->provisioner->createRelative(
            $family,
            $request->input('name'),
            $request->input('email'),
            $request->input('password'),
            $request->filled('member_id') ? $request->integer('member_id') : null,
        );

        return response()->json($this->credentials($family->name, $result['user'], $result['password']), 201);
    }

    public function toggle(User $user): JsonResponse
    {
        $this->authorize('update', $user);

        $user->update(['active' => ! $user->active]);

        if (! $user->active) {
            $this->provisioner->forgetSessions($user);
            $user->tokens()->delete();
        }

        ActivityLog::record($user->active ? 'login.enabled' : 'login.disabled', ['email' => $user->email], $user->family_id);

        return response()->json(UserResource::login($user));
    }

    public function resetPassword(Request $request, User $user): JsonResponse
    {
        $this->authorize('update', $user);

        $password = $this->provisioner->resetPassword($user);
        $user->tokens()->delete();

        return response()->json($this->credentials($request->user()->family->name, $user, $password));
    }

    /**
     * @return array{login: array<string, mixed>, temporary_password: string, message: string}
     */
    private function credentials(string $family, User $user, string $password): array
    {
        return [
            'login' => UserResource::login($user->fresh()),
            'temporary_password' => $password,
            // Same ready-to-send text as the website's login card.
            'message' => "Hello {$user->name},\n"
                ."Here is your login for the {$family} SmartMMS account.\n\n"
                .'Website: '.route('login')."\n"
                ."Email: {$user->email}\n"
                ."Temporary password: {$password}\n\n"
                .'You will be asked to choose your own password when you log in.',
        ];
    }
}
