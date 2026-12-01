<?php

namespace App\Services;

use App\Models\DoseLog;
use Illuminate\Validation\ValidationException;

/**
 * "Taken" and "Missed" pressed on the phone (app) or the website instead of on the box.
 *
 * The box learns about it at its next sync (DeviceSyncService "resolved"), so its buzzer and
 * light stop. Everything that closes a dose records who did it (resolved_via).
 */
class DoseActions
{
    /**
     * The dose was taken. Also allowed for a dose already marked missed (the family took it late and
     * corrects the record). Pressing it twice changes nothing.
     */
    public function confirm(DoseLog $log): DoseLog
    {
        $this->guardNotTooEarly($log);

        if ($log->status !== DoseLog::STATUS_CONFIRMED) {
            $log->forceFill([
                'status' => DoseLog::STATUS_CONFIRMED,
                'confirmed_at' => now(),
                'resolved_via' => DoseLog::VIA_APP,
                'resolved_at' => now(),
            ])->save();
        }

        return $log;
    }

    /**
     * The dose was not taken. A dose that is already taken cannot be turned into "missed" here
     * (that would hide a real intake): the family sees a clear message instead.
     */
    public function miss(DoseLog $log): DoseLog
    {
        if ($log->status === DoseLog::STATUS_CONFIRMED) {
            throw ValidationException::withMessages([
                'dose' => ['This dose was already marked as taken.'],
            ]);
        }

        $this->guardNotTooEarly($log);

        if ($log->status !== DoseLog::STATUS_MISSED) {
            $log->forceFill([
                'status' => DoseLog::STATUS_MISSED,
                'resolved_via' => DoseLog::VIA_APP,
                'resolved_at' => now(),
            ])->save();
        }

        return $log;
    }

    private function guardNotTooEarly(DoseLog $log): void
    {
        $limit = now()->addMinutes((int) config('smartmms.dose.early_minutes', 60));

        if ($log->scheduled_for->gt($limit)) {
            throw ValidationException::withMessages([
                'dose' => ['It is not time for this dose yet.'],
            ]);
        }
    }
}
