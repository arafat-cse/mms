<?php

namespace App\Services\Push;

/**
 * One push alert for one phone: a title, a body and the data the app uses to open the right page.
 */
class PushMessage
{
    public const CHANNEL = 'smartmms_alerts';

    /**
     * @param  array<string, string>  $data  all values are strings (FCM rule)
     */
    public function __construct(
        public readonly string $title,
        public readonly string $body,
        public readonly array $data,
    ) {
    }

    /**
     * The "message" object of the FCM HTTP v1 API.
     *
     * @return array<string, mixed>
     */
    public function toFcm(string $token): array
    {
        return [
            'token' => $token,
            'notification' => ['title' => $this->title, 'body' => $this->body],
            'data' => array_map('strval', $this->data),
            'android' => [
                'priority' => 'high',
                'notification' => ['channel_id' => self::CHANNEL],
            ],
        ];
    }
}
