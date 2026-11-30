<?php

namespace App\Policies;

use App\Models\User;
use App\Policies\Concerns\ChecksFamily;

/**
 * Who may manage the family's logins. Registered for the User model in AppServiceProvider.
 * The family owner, and only for family_user logins of that family (never the owner, never self).
 */
class FamilyLoginPolicy
{
    use ChecksFamily;

    public function viewAny(User $user): bool
    {
        return $user->hasOwnerRights();
    }

    public function create(User $user): bool
    {
        return $user->hasOwnerRights();
    }

    public function update(User $user, User $target): bool
    {
        return $this->manages($user, $target);
    }

    public function delete(User $user, User $target): bool
    {
        return $this->manages($user, $target);
    }

    private function manages(User $user, User $target): bool
    {
        return $user->hasOwnerRights()
            && $target->isFamilyUser()
            && $user->isNot($target)
            && $this->inSameFamily($user, $target->family_id);
    }
}
