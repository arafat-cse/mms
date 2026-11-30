<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\FamilyResource;
use App\Http\Resources\V1\UserResource;
use App\Models\User;
use App\Support\ApiToken;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\ValidationException;

/**
 * Log in from the mobile app (family logins only) and get a Sanctum token. Same rules and texts as
 * the website's family login page.
 */
class AuthController extends Controller
{
    private const MAX_ATTEMPTS = 5;

    private const DECAY_SECONDS = 60;

    public function login(Request $request): JsonResponse
    {
        $request->merge(['email' => strtolower(trim((string) $request->input('email')))]);

        $request->validate([
            'email' => ['required', 'string', 'email', 'max:255', 'not_regex:/[\x00-\x1F\x7F]/'],
            'password' => ['required', 'string'],
            'device_name' => ['nullable', 'string', 'max:100'],
        ], [
            'email.required' => 'Please type your email.',
            'email.email' => 'That does not look like an email address.',
            'password.required' => 'Please type your password.',
        ]);

        $key = 'api-login|'.$request->input('email').'|'.$request->ip();

        if (RateLimiter::tooManyAttempts($key, self::MAX_ATTEMPTS)) {
            $seconds = RateLimiter::availableIn($key);

            throw ValidationException::withMessages([
                'email' => "Too many tries. Please wait {$seconds} seconds and try again.",
            ]);
        }

        $user = User::query()->where('email', $request->input('email'))->first();

        // Same text for "no such user", "wrong password" and "not a family login".
        if ($user === null
            || ! Hash::check((string) $request->input('password'), $user->password)
            || ! $user->isFamilyMember()) {
            RateLimiter::hit($key, self::DECAY_SECONDS);

            throw ValidationException::withMessages(['email' => 'Wrong email or password.']);
        }

        if (! $user->active) {
            throw ValidationException::withMessages(['email' => 'This login is switched off. Please contact support.']);
        }

        if ($user->family === null || ! $user->family->active) {
            throw ValidationException::withMessages(['email' => 'This family account is switched off. Please contact support.']);
        }

        RateLimiter::clear($key);

        $deviceName = trim((string) $request->input('device_name')) ?: 'SmartMMS app';
        $token = ApiToken::issue($user, $deviceName);

        return response()->json([
            'token' => $token,
            'user' => (new UserResource($user))->resolve($request),
            'family' => (new FamilyResource($user->family))->for($user)->resolve($request),
        ]);
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->noContent();
    }
}
