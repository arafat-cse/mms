<?php

namespace App\Http\Requests\Api\V1;

use App\Http\Requests\Api\V1\Concerns\MapsApiFields;
use App\Http\Requests\Family\SaveMemberRequest;
use App\Models\Member;
use Illuminate\Validation\Rule;

/**
 * Add or edit a member from the app: "type" (general | diabetic) instead of the website's "diabetic" switch.
 */
class SaveMemberApiRequest extends SaveMemberRequest
{
    use MapsApiFields;

    protected function apiFieldMap(): array
    {
        return ['type' => 'diabetic'];
    }

    protected function prepareForValidation(): void
    {
        $this->merge(['diabetic' => $this->input('type') === Member::TYPE_DIABETIC]);

        parent::prepareForValidation();
    }

    public function rules(): array
    {
        return parent::rules() + [
            'type' => ['nullable', Rule::in([Member::TYPE_GENERAL, Member::TYPE_DIABETIC])],
        ];
    }

    public function messages(): array
    {
        return parent::messages() + ['type.in' => 'Please choose General or Diabetic.'];
    }
}
