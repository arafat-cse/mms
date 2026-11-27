<?php

namespace App\Http\Resources\V1;

use App\Models\Device;
use App\Support\ApiFormat;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * A box in short: name, compartments and whether it is online. The token is never shown.
 *
 * @mixin Device
 */
class BoxBriefResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return self::fields($this->resource);
    }

    /**
     * @return array<string, mixed>
     */
    public static function fields(Device $device): array
    {
        return [
            'id' => $device->id,
            'serial' => $device->serial,
            'name' => $device->name,
            'slot_count' => (int) $device->slot_count,
            'status' => ApiFormat::boxStatus($device),
            'last_seen_at' => ApiFormat::utc($device->last_seen_at),
            'temp_alarm' => (bool) $device->temp_alarm,
            'time_valid' => (bool) $device->time_valid,
        ];
    }
}
