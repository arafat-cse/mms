<?php

namespace App\Http\Requests\Api\V1;

use App\Http\Requests\Api\V1\Concerns\MapsApiFields;
use App\Http\Requests\Family\UpdateScheduleRequest;

class UpdateScheduleApiRequest extends UpdateScheduleRequest
{
    use MapsApiFields;

    protected function apiFieldMap(): array
    {
        return ['meal' => 'meal_relation'];
    }

    protected function prepareForValidation(): void
    {
        $this->mapApiFields();

        parent::prepareForValidation();
    }
}
