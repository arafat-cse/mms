<?php

namespace App\Policies\Concerns;

use App\Models\User;

trait ChecksFamily
{
    /**
     * Family data is only for logins of that family. Company logins (super admin and admin)
     * never see medicines, doses, glucose or member details: they see counts only.
     */
    public function before(User $user, string $ability): ?bool
    {
        return $user->isFamilyMember() ? null : false;
    }

    protected function inSameFamily(User $user, int|string|null $familyId): bool
    {
        return $familyId !== null
            && $user->currentFamilyId() !== null
            && (int) $user->currentFamilyId() === (int) $familyId;
    }

    /**
     * Same family, and for a member login only its own member.
     */
    protected function seesMember(User $user, int|string|null $memberId, int|string|null $familyId): bool
    {
        return $memberId !== null && $user->canSeeMember((int) $memberId, $familyId === null ? null : (int) $familyId);
    }
}
