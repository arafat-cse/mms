<?php

namespace App\Services\Push;

use App\Models\PushToken;
use Illuminate\Support\Facades\Log;

/**
 * Development driver: writes the alert to the log instead of sending it.
 */
class LogPushSender implements PushSender
{
    public function send(PushToken $token, PushMessage $message): bool
    {
        Log::info('Push alert (log driver)', [
            'user_id' => $token->user_id,
            'locale' => $token->locale,
            'title' => $message->title,
            'body' => $message->body,
            'data' => $message->data,
        ]);

        return true;
    }
}
