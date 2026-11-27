<?php

namespace App\Http\Resources\V1;

use App\Models\Device;
use App\Models\Member;
use App\Support\ApiFormat;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Collection;

/**
 * A box with live status and settings (Boxes page). The token is never shown.
 * Pass the family's members without a box with withFreeMembers() for "give_to".
 *
 * @mixin Device
 */
class BoxResource extends JsonResource
{
    /**
     * @var Collection<int, Member>|null
     */
    private ?Collection $freeMembers = null;

    /**
     * @param  Collection<int, Member>  $members
     */
    public function withFreeMembers(Collection $members): self
    {
        $this->freeMembers = $members;

        return $this;
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $member = $this->member;
        $free = $member === null && $this->freeMembers !== null ? $this->freeMembers : collect();

        return BoxBriefResource::fields($this->resource) + [
            'member' => $member !== null ? MemberResource::brief($member) : null,
            'rssi' => $this->last_rssi,
            'signal' => ApiFormat::signal($this->last_rssi),
            'firmware' => $this->fw_version,
            'last_temp_c' => $this->last_temp_c,
            'temperature' => ApiFormat::temperature($this->resource),
            'slot_labels' => array_values($this->slotLabels()),
            'settings' => [
                'tz_offset_min' => (int) $this->tz_offset_min,
                'snooze_minutes' => (int) $this->snooze_minutes,
                'missed_after_minutes' => (int) $this->missed_after_minutes,
                'sync_interval_sec' => (int) $this->sync_interval_sec,
                'buzzer_enabled' => (bool) $this->buzzer_enabled,
                'temp_monitor' => (bool) $this->temp_monitor,
                'temp_min' => (float) $this->temp_min,
                'temp_max' => (float) $this->temp_max,
            ],
            'test_pending' => $this->pending_command === 'test',
            'can_unassign' => $member !== null && $request->user()->can('unassign', $this->resource),
            'give_to' => $free->map(fn (Member $m) => MemberResource::brief($m))->values()->all(),
        ];
    }
}
