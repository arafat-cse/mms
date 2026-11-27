<?php

namespace App\Http\Requests\Api\V1;

use App\Http\Requests\Family\GlucoseRequest;

/**
 * A glucose reading from the app. "measured_at" is the member's local time as "YYYY-MM-DD HH:MM"
 * (the website's "YYYY-MM-DDTHH:MM" is accepted too).
 */
class GlucoseApiRequest extends GlucoseRequest
{
    protected function prepareForValidation(): void
    {
        if (is_string($this->input('measured_at'))) {
            $this->merge(['measured_at' => str_replace(' ', 'T', trim($this->input('measured_at')))]);
        }
    }
}
