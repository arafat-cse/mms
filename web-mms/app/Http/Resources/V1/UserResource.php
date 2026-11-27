<?php

namespace App\Http\Resources\V1;

use App\Models\User;
use App\Support\ApiFormat;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * A login: the user themself (/me) or a row of the family logins page.
 *
 * @mixin User
 */
class UserResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'role' => $this->role,
            'is_owner' => $this->isFamilyOwner(),
            'must_change_password' => (bool) $this->must_change_password,
        ];
    }

    /**
     * The longer form used on the family logins page.
     *
     * @return array<string, mixed>
     */
    public static function login(User $user): array
    {
        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'role' => $user->role,
            'is_owner' => $user->isFamilyOwner(),
            'active' => (bool) $user->active,
            'must_change_password' => (bool) $user->must_change_password,
            'created_at' => ApiFormat::utc($user->created_at),
        ];
    }
}
