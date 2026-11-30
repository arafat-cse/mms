<?php

namespace App\Providers;

use App\Services\PrescriptionScan\ClaudePrescriptionReader;
use App\Services\PrescriptionScan\FakePrescriptionReader;
use App\Services\PrescriptionScan\PrescriptionReader;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

/**
 * Picks the prescription reader from config('smartmms.prescription_scan.driver').
 */
class PrescriptionScanServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(PrescriptionReader::class, function () {
            $config = config('smartmms.prescription_scan');

            return match ($config['driver'] ?? 'claude') {
                'fake' => new FakePrescriptionReader(),
                default => new ClaudePrescriptionReader(
                    $config['api_key'] ?? null,
                    $config['model'] ?? 'claude-opus-5-5',
                    $config['effort'] ?? 'high',
                ),
            };
        });
    }

    public function boot(): void
    {
        // Its own counter: the general API throttle must not use up the scans (each scan costs money).
        RateLimiter::for('prescription-scan', function (Request $request) {
            return Limit::perHour((int) config('smartmms.prescription_scan.per_hour', 20))
                ->by('prescription-scan:'.($request->user()?->id ?? $request->ip()));
        });
    }
}
