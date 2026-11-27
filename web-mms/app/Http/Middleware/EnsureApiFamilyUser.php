<?php

namespace App\Http\Middleware;

use App\Support\ApiToken;
use Closure;
use Illuminate\Http\Request;
use Laravel\Sanctum\PersonalAccessToken;
use Symfony\Component\HttpFoundation\Response;

/**
 * Mobile API (/api/v1): only family logins, only while the login and the family are switched on,
 * and only with a token made with the user's current password.
 */
class EnsureApiFamilyUser
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user === null || ! $user->isFamilyMember()) {
            return response()->json(['message' => 'This app is for family logins only.'], 403);
        }

        $token = $user->currentAccessToken();

        // The password was changed or reset since this app logged in: log the app out.
        if ($token instanceof PersonalAccessToken && ! ApiToken::matchesPassword($token, $user)) {
            $token->delete();

            return response()->json([
                'message' => 'Your password was changed. Please log in again.',
                'code' => 'password_changed',
            ], 401);
        }

        $message = null;

        if (! $user->active) {
            $message = 'This login is switched off. Please contact support.';
        } elseif ($user->family === null || ! $user->family->active) {
            $message = 'This family account is switched off. Please contact support.';
        }

        if ($message !== null) {
            $user->tokens()->delete();

            return response()->json(['message' => $message, 'code' => 'account_disabled'], 401);
        }

        return $next($request);
    }
}
