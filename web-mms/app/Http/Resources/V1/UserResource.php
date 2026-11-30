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
            // Member login: sees and manages only this member. null = the whole family.
            'member_id' => $this->member_id,
            'member' => self::memberBrief($this->resource),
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
            'member_id' => $user->member_id,
            'member' => self::memberBrief($user),
            'created_at' => ApiFormat::utc($user->created_at),
        ];
    }

    /**
     * @return array{id: int, name: string, color: ?string}|null
     */
    private static function memberBrief(User $user): ?array
    {
        if ($user->member_id === null || $user->member === null) {
            return null;
        }

        return ['id' => $user->member->id, 'name' => $user->member->name, 'color' => $user->member->color];
    }
}
