<?php

namespace App\Http\Requests\Api\V1\Concerns;

use Illuminate\Contracts\Validation\Validator;
use Illuminate\Validation\ValidationException;

/**
 * The mobile API uses a few clearer field names than the website forms (for example "meal" instead of
 * "meal_relation"). The API requests extend the website requests, copy the API names onto the website
 * names before validation, and give errors back under the API names.
 */
trait MapsApiFields
{
    /**
     * @return array<string, string> API field => website field
     */
    abstract protected function apiFieldMap(): array;

    protected function mapApiFields(): void
    {
        $merge = [];

        foreach ($this->apiFieldMap() as $api => $web) {
            if ($this->exists($api)) {
                $merge[$web] = $this->input($api);
            }
        }

        $this->merge($merge);
    }

    protected function failedValidation(Validator $validator): void
    {
        $toApi = array_flip($this->apiFieldMap());
        $errors = [];

        foreach ($validator->errors()->messages() as $key => $messages) {
            $first = explode('.', $key, 2)[0];
            $apiKey = isset($toApi[$first]) ? $toApi[$first].substr($key, strlen($first)) : $key;
            $errors[$apiKey] = array_merge($errors[$apiKey] ?? [], $messages);
        }

        throw ValidationException::withMessages($errors);
    }
}
