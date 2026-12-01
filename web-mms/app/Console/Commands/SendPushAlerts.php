<?php

namespace App\Console\Commands;

use App\Services\PushAlerts;
use Illuminate\Console\Command;

/**
 * Pushes reminders (dose due / closed), missed doses, temperature alarms and offline boxes to the family's phones.
 * Scheduled every minute (routes/console.php).
 */
class SendPushAlerts extends Command
{
    protected $signature = 'smartmms:push-alerts';

    protected $description = 'Push dose reminders, missed doses, temperature alarms and offline boxes to the mobile app';

    public function handle(PushAlerts $alerts): int
    {
        $counts = $alerts->run();

        $this->info(sprintf(
            'Alerts: %d due, %d closed, %d missed, %d temperature, %d offline. Phones reached: %d.',
            $counts['due'],
            $counts['resolved'],
            $counts['missed'],
            $counts['temperature'],
            $counts['offline'],
            $counts['sent'],
        ));

        return self::SUCCESS;
    }
}
