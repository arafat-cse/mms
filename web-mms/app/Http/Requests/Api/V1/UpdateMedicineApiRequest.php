<?php

namespace App\Http\Requests\Api\V1;

use App\Http\Requests\Api\V1\Concerns\MapsApiFields;
use App\Http\Requests\Family\UpdateMedicineRequest;

class UpdateMedicineApiRequest extends UpdateMedicineRequest
{
    use MapsApiFields;

    protected function apiFieldMap(): array
    {
        return ['notes' => 'instructions'];
    }

    protected function prepareForValidation(): void
    {
        $this->mapApiFields();

        parent::prepareForValidation();
    }
}
