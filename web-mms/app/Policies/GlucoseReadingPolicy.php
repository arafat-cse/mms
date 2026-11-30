<?php

namespace App\Policies;

use App\Models\GlucoseReading;
use App\Models\Member;
use App\Models\User;
use App\Policies\Concerns\ChecksFamily;

class GlucoseReadingPolicy
{
    use ChecksFamily;

    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, GlucoseReading $reading): bool
    {
        return $this->seesMember($user, $reading->member_id, $reading->member?->family_id);
    }

    /**
     * Use as: $this->authorize('create', [GlucoseReading::class, $member]).
     */
    public function create(User $user, Member $member): bool
    {
        return $this->seesMember($user, $member->id, $member->family_id);
    }

    public function update(User $user, GlucoseReading $reading): bool
    {
        return $this->seesMember($user, $reading->member_id, $reading->member?->family_id);
    }

    public function delete(User $user, GlucoseReading $reading): bool
    {
        return $this->seesMember($user, $reading->member_id, $reading->member?->family_id);
    }
}
