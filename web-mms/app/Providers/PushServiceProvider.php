<?php

namespace App\Providers;

use App\Services\Push\FcmPushSender;
use App\Services\Push\LogPushSender;
use App\Services\Push\NullPushSender;
use App\Services\Push\PushSender;
use Illuminate\Support\ServiceProvider;

/**
 * Picks the push driver from config('smartmms.push.driver').
 */
class PushServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(PushSender::class, function () {
            return match (config('smartmms.push.driver')) {
                'fcm' => new FcmPushSender(
                    config('smartmms.push.fcm.credentials'),
                    config('smartmms.push.fcm.project_id'),
                ),
                'null' => new NullPushSender(),
                default => new LogPushSender(),
            };
        });
    }
}
