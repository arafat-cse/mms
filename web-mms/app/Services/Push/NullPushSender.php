<?php

namespace App\Services\Push;

use App\Models\PushToken;

/**
 * Push switched off (PUSH_DRIVER=null): alerts are dropped.
 */
class NullPushSender implements PushSender
{
    public function send(PushToken $token, PushMessage $message): bool
    {
        return true;
    }
}
