<?php

namespace App\Http\Resources\V1;

use App\Models\Medicine;
use App\Support\ApiFormat;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * A medicine with its dose times. Load "member.device" and "schedules" first.
 *
 * @mixin Medicine
 */
class MedicineResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $schedules = $this->schedules->sortBy([['time', 'asc'], ['id', 'asc']])->values();

        return [
            'id' => $this->id,
            'member_id' => $this->member_id,
            'name' => $this->name,
            'strength' => $this->strength,
            'kind' => $this->kind,
            'insulin_type' => $this->insulin_type,
            'notes' => $this->instructions,
            'slot' => $this->slot,
            'slot_label' => ApiFormat::slotLabel($this->resource, $this->member?->device),
            'active' => (bool) $this->active,
            'schedules' => ScheduleResource::collection($schedules)->resolve($request),
        ];
    }
}
