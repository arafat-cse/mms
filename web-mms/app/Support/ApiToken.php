<?php

namespace App\Support;

use App\Models\User;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Mobile app tokens (Sanctum). Each token stores a fingerprint of the password it was made with,
 * so a new password (set on the website, by the owner or by the company) ends every older app login
 * without touching any website code.
 */
class ApiToken
{
    public static function fingerprint(User $user): string
    {
        return hash_hmac('sha256', (string) $user->getAuthPassword(), (string) config('app.key'));
    }

    /**
     * Create a token for the app and return the plain text (shown once, to the app).
     */
    public static function issue(User $user, string $name): string
    {
        $new = $user->createToken($name);
        $new->accessToken->forceFill(['password_fingerprint' => self::fingerprint($user)])->save();

        return $new->plainTextToken;
    }

    public static function matchesPassword(PersonalAccessToken $token, User $user): bool
    {
        return $token->password_fingerprint !== null
            && hash_equals((string) $token->password_fingerprint, self::fingerprint($user));
    }

    public static function refresh(PersonalAccessToken $token, User $user): void
    {
        $token->forceFill(['password_fingerprint' => self::fingerprint($user)])->save();
    }
}
