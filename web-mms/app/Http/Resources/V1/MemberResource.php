<?php

namespace App\Http\Resources\V1;

use App\Models\Member;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Member
 */
class MemberResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $device = $this->device;

        return [
            'id' => $this->id,
            'name' => $this->name,
            'relation' => $this->relation,
            'age' => $this->age,
            'color' => $this->color,
            'notes' => $this->notes,
            'type' => $this->type,
            'diabetes_type' => $this->diabetes_type,
            'glucose_low' => $this->glucose_low,
            'glucose_high' => $this->glucose_high,
            'box' => $device !== null ? BoxBriefResource::fields($device) : null,
        ];
    }

    /**
     * MemberBrief: enough to show a coloured name.
     *
     * @return array{id: int, name: string, color: ?string}
     */
    public static function brief(Member $member): array
    {
        return ['id' => $member->id, 'name' => $member->name, 'color' => $member->color];
    }
}
