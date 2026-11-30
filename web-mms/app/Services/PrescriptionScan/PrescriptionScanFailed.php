<?php

namespace App\Services\PrescriptionScan;

use RuntimeException;

/**
 * The prescription could not be read (service down, busy, declined, broken answer).
 * The message is for the server log only; people see a general, translated text.
 */
class PrescriptionScanFailed extends RuntimeException
{
    public function __construct(string $message, public readonly bool $busy = false, ?\Throwable $previous = null)
    {
        parent::__construct($message, 0, $previous);
    }
}
