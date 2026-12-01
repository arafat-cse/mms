<?php

namespace App\Policies;

use App\Models\DoseLog;
use App\Models\User;
use App\Policies\Concerns\ChecksFamily;

/**
 * Closing a dose ("Taken" / "Missed") from the phone or website: same family, and a member login
 * only for its own member.
 */
class DoseLogPolicy
{
    use ChecksFamily;

    public function update(User $user, DoseLog $log): bool
    {
        return $this->seesMember($user, $log->member_id, $log->member?->family_id);
    }
}
