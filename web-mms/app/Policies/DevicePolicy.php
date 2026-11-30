<?php

namespace App\Policies;

use App\Models\Device;
use App\Models\User;
use App\Policies\Concerns\ChecksFamily;

class DevicePolicy
{
    use ChecksFamily;

    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Device $device): bool
    {
        return $this->ownBox($user, $device);
    }

    /**
     * Change box settings.
     */
    public function update(User $user, Device $device): bool
    {
        return $this->ownBox($user, $device);
    }

    /**
     * Give a box to a member. Not for a member login (it manages only its own box).
     */
    public function assign(User $user, Device $device): bool
    {
        return ! $user->isMemberLogin() && $this->inSameFamily($user, $device->family_id);
    }

    /**
     * Take a box away from a member. Owner only.
     */
    public function unassign(User $user, Device $device): bool
    {
        return $user->hasOwnerRights() && $this->inSameFamily($user, $device->family_id);
    }

    /**
     * "Test box" button (beep + LED chase).
     */
    public function test(User $user, Device $device): bool
    {
        return $this->ownBox($user, $device);
    }

    /**
     * A box of the family; for a member login only the box given to its member.
     */
    private function ownBox(User $user, Device $device): bool
    {
        if (! $this->inSameFamily($user, $device->family_id)) {
            return false;
        }

        return $user->memberId() === null || (int) $device->member_id === $user->memberId();
    }
}
