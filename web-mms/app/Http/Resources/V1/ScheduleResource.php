<?php

namespace App\Http\Resources\V1;

use App\Models\Schedule;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One dose time of a medicine.
 *
 * @mixin Schedule
 */
class ScheduleResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'medicine_id' => $this->medicine_id,
            'time' => $this->timeHm(),
            'days' => $this->days(),
            'days_label' => $this->daysLabel(),
            'dose_text' => $this->dose_text,
            'insulin_units' => $this->insulin_units,
            'meal' => $this->meal_relation ?? Schedule::MEAL_ANY,
            'start_date' => $this->start_date?->format('Y-m-d'),
            'end_date' => $this->end_date?->format('Y-m-d'),
            'enabled' => (bool) $this->enabled,
        ];
    }
}
