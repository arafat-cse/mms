<?php

namespace App\Http\Requests\Family;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The owner makes a login for a relative.
 */
class StoreRelativeLoginRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->hasOwnerRights() === true;
    }

    protected function prepareForValidation(): void
    {
        $this->merge(['email' => strtolower(trim((string) $this->input('email')))]);
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'not_regex:/[\x00-\x1F\x7F]/', 'unique:users,email'],
            'password' => ['nullable', 'string', 'min:8', 'max:100'],
            // Empty = a login for the whole family; a member = a login that sees only that member.
            'member_id' => ['nullable', 'integer', Rule::exists('members', 'id')->where('family_id', $this->user()?->currentFamilyId() ?? 0)],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'name.required' => 'Please type the name of your relative.',
            'email.required' => 'Please type the email they will log in with.',
            'email.email' => 'That does not look like an email address.',
            'email.unique' => 'A login with this email already exists. Use a different email.',
            'password.min' => 'The temporary password needs at least 8 characters (or leave it empty to make one).',
            'member_id.exists' => 'Please choose a member of your family.',
        ];
    }
}
