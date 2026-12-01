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
     * @param  bool  $dataOnly  true = no "notification" part: the app itself shows the alert (with the
     *                          family's own sound choice and the Taken / Missed buttons) or only updates
     *                          its widget. Title and body then travel inside "data".
     */
    public function __construct(
        public readonly string $title,
        public readonly string $body,
        public readonly array $data,
        public readonly bool $dataOnly = false,
    ) {
    }

    /**
     * The "message" object of the FCM HTTP v1 API.
     *
     * @return array<string, mixed>
     */
    public function toFcm(string $token): array
    {
        if ($this->dataOnly) {
            return [
                'token' => $token,
                'data' => array_map('strval', $this->data + ['title' => $this->title, 'body' => $this->body]),
                // High priority wakes the app even when the phone is dozing; a reminder is useless if late.
                'android' => ['priority' => 'high', 'ttl' => '900s'],
            ];
        }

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
