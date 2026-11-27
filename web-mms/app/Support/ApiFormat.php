<?php

namespace App\Support;

use App\Models\Device;
use App\Models\Medicine;
use Carbon\CarbonInterface;

/**
 * Small formatting helpers shared by the mobile API resources (/api/v1).
 */
class ApiFormat
{
    /**
     * UTC ISO 8601 with a "Z", or null.
     */
    public static function utc(?CarbonInterface $time): ?string
    {
        return $time?->copy()->utc()->format('Y-m-d\TH:i:s\Z');
    }

    /**
     * A website label without the leading symbol ("✔ Taken" -> "Taken").
     */
    public static function plain(string $label): string
    {
        return trim((string) preg_replace('/^[^\p{L}\p{N}]+/u', '', $label));
    }

    /**
     * Name of the compartment a medicine sits in, or null when it has none.
     */
    public static function slotLabel(Medicine $medicine, ?Device $device): ?string
    {
        if ($medicine->slot === null) {
            return null;
        }

        return $device !== null ? $device->slotLabel((int) $medicine->slot) : "Compartment {$medicine->slot}";
    }

    public static function boxStatus(Device $device): string
    {
        if ($device->last_seen_at === null) {
            return 'never';
        }

        return $device->isOnline() ? 'online' : 'offline';
    }

    /**
     * Wi-Fi signal in words, the same thresholds as the website's Boxes page.
     */
    public static function signal(?int $rssi): ?string
    {
        if ($rssi === null) {
            return null;
        }

        return match (true) {
            $rssi >= -60 => 'Strong',
            $rssi >= -75 => 'Good',
            $rssi >= -85 => 'Weak',
            default => 'Very weak',
        };
    }

    /**
     * @return array{state: string, label: string, tone: string}
     */
    public static function temperature(Device $device): array
    {
        $state = $device->temperatureState();

        return [
            'state' => strtolower(str_replace(' ', '_', $state['text'])),
            'label' => $state['text'],
            'tone' => $state['tone'],
        ];
    }
}
