<?php

namespace App\Http\Requests\Api\V1;

use App\Http\Requests\Api\V1\Concerns\MapsApiFields;
use App\Http\Requests\Family\SaveMedicineRequest;

/**
 * The add-medicine wizard in one call from the app.
 */
class SaveMedicineApiRequest extends SaveMedicineRequest
{
    use MapsApiFields;

    protected function apiFieldMap(): array
    {
        return ['notes' => 'instructions', 'meal' => 'meal_relation'];
    }

    protected function prepareForValidation(): void
    {
        $this->mapApiFields();

        parent::prepareForValidation();
    }
}
