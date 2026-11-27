<?php

namespace App\Http\Resources\V1;

use App\Models\DoseLog;
use App\Services\TodayDoses;
use App\Support\ApiFormat;
use App\Support\DoseStatus;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One dose (a dose_logs row). Load "schedule.medicine" and "member.device" first.
 * Local date and time are in the member's box timezone, like on the website.
 *
 * @mixin DoseLog
 */
class DoseResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $schedule = $this->schedule;
        $medicine = $schedule->medicine;
        $member = $this->member;
        $device = $member->device;

        $timezone = app(TodayDoses::class)->timezoneFor($device);
        $local = $this->scheduled_for->copy()->setTimezone($timezone);
        $status = DoseStatus::present($this->resource, now());

        return [
            'id' => $this->id,
            'schedule_id' => $this->schedule_id,
            'member' => MemberResource::brief($member),
            'medicine' => [
                'id' => $medicine->id,
                'name' => $medicine->name,
                'strength' => $medicine->strength,
                'kind' => $medicine->kind,
            ],
            'slot' => $medicine->slot,
            'slot_label' => ApiFormat::slotLabel($medicine, $device),
            'dose_text' => $schedule->dose_text,
            'insulin_units' => $schedule->insulin_units,
            'insulin_type' => $medicine->insulin_type,
            'meal' => $schedule->meal_relation ?? 'any',
            'scheduled_for' => ApiFormat::utc($this->scheduled_for),
            'local_date' => $local->format('Y-m-d'),
            'local_time' => $local->format('H:i'),
            'status' => [
                'key' => $status['key'],
                'label' => ApiFormat::plain($status['label']),
                'tone' => $status['tone'],
            ],
            'confirmed_at' => ApiFormat::utc($this->confirmed_at),
            'confirmed_local_time' => $this->confirmed_at?->copy()->setTimezone($timezone)->format('H:i'),
            'snooze_count' => (int) $this->snooze_count,
        ];
    }
}
