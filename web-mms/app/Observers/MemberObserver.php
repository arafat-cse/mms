<?php

namespace App\Observers;

use App\Models\ActivityLog;
use App\Models\Device;
use App\Models\Member;
use App\Models\User;

class MemberObserver
{
    /**
     * The database later sets devices.member_id to NULL without model events,
     * so the box must be told here that its schedules changed.
     */
    public function deleting(Member $member): void
    {
        Device::bumpForMember($member->id);

        // A login limited to this member must not silently become a whole-family login when the
        // database clears users.member_id: switch it off first.
        User::query()->where('member_id', $member->id)->update(['active' => false]);
    }

    public function created(Member $member): void
    {
        ActivityLog::record('member.created', [
            'member_id' => $member->id,
            'name' => $member->name,
        ], $member->family_id);
    }

    public function deleted(Member $member): void
    {
        ActivityLog::record('member.deleted', [
            'member_id' => $member->id,
            'name' => $member->name,
        ], $member->family_id);
    }
}
