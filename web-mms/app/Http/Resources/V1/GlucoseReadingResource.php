<?php

namespace App\Http\Resources\V1;

use App\Models\GlucoseReading;
use App\Services\TodayDoses;
use App\Support\ApiFormat;
use App\Support\GlucoseLevel;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One glucose reading. Load "member.device" and "enteredBy" first.
 *
 * @mixin GlucoseReading
 */
class GlucoseReadingResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $member = $this->member;
        $local = $this->measured_at->copy()->setTimezone(app(TodayDoses::class)->timezoneFor($member->device));

        return [
            'id' => $this->id,
            'member_id' => $this->member_id,
            'value_mgdl' => $this->value_mgdl,
            'context' => $this->context,
            'level' => self::levelInfo($this->resource->level($member)),
            'measured_at' => ApiFormat::utc($this->measured_at),
            'local_date' => $local->format('Y-m-d'),
            'local_time' => $local->format('H:i'),
            'note' => $this->note,
            'entered_by' => $this->enteredBy?->name,
        ];
    }

    /**
     * @return array{key: string, label: string, tone: string}
     */
    public static function levelInfo(string $level): array
    {
        $present = GlucoseLevel::present($level);

        return ['key' => $level, 'label' => $present['text'], 'tone' => $present['tone']];
    }
}
