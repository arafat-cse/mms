<?php

namespace App\Policies;

use App\Models\Member;
use App\Models\User;
use App\Policies\Concerns\ChecksFamily;

class MemberPolicy
{
    use ChecksFamily;

    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Member $member): bool
    {
        return $this->seesMember($user, $member->id, $member->family_id);
    }

    /**
     * Adding a member: whole-family logins only (a member login manages only itself).
     */
    public function create(User $user): bool
    {
        return ! $user->isMemberLogin();
    }

    public function update(User $user, Member $member): bool
    {
        return $this->seesMember($user, $member->id, $member->family_id);
    }

    /**
     * Only the family owner may delete a member.
     */
    public function delete(User $user, Member $member): bool
    {
        return $user->hasOwnerRights() && $this->inSameFamily($user, $member->family_id);
    }
}
