<?php

namespace App\Services\Push;

use App\Models\PushToken;

/**
 * Sends one push alert to one phone. Chosen by PUSH_DRIVER (fcm, log, null).
 */
interface PushSender
{
    /**
     * @return bool true when the alert was handed over; a dead phone token is deleted and gives false
     */
    public function send(PushToken $token, PushMessage $message): bool;
}
