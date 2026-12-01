<?php

namespace App\Support;

use App\Http\Resources\V1\UserResource;
use App\Models\User;

/**
 * The one-time login details, as the app and the website show them (same ready-to-send text).
 */
class LoginCredentials
{
    /**
     * @return array{login: array<string, mixed>, temporary_password: string, message: string}
     */
    public static function forApi(string $family, User $user, string $password): array
    {
        return [
            'login' => UserResource::login($user->fresh()),
            'temporary_password' => $password,
            'message' => "Hello {$user->name},\n"
                ."Here is your login for the {$family} SmartMMS account.\n\n"
                .'Website: '.route('login')."\n"
                ."Email: {$user->email}\n"
                ."Temporary password: {$password}\n\n"
                .'You will be asked to choose your own password when you log in.',
        ];
    }

    /**
     * The flash data the website's credentials card reads.
     *
     * @return array<string, string>
     */
    public static function forWeb(string $family, User $user, string $password): array
    {
        return [
            'family' => $family,
            'name' => $user->name,
            'email' => $user->email,
            'password' => $password,
            'login_url' => route('login'),
            'intro' => "Here is your login for the {$family} SmartMMS account.",
        ];
    }
}
