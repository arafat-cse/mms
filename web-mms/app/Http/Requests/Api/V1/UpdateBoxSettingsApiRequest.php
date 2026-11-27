<?php

namespace App\Http\Requests\Api\V1;

use App\Http\Requests\Family\UpdateBoxSettingsRequest;

/**
 * Box settings from the app. "slot_labels" comes as a plain list (first = compartment 1); the website
 * form numbers them from 1, so the list is renumbered before the website rules run.
 */
class UpdateBoxSettingsApiRequest extends UpdateBoxSettingsRequest
{
    protected function prepareForValidation(): void
    {
        $labels = $this->input('slot_labels');

        if (is_array($labels) && array_is_list($labels)) {
            $numbered = [];
            foreach ($labels as $index => $label) {
                $numbered[$index + 1] = $label;
            }

            $this->merge(['slot_labels' => $numbered]);
        }
    }
}
