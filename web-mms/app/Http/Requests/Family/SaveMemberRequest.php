<?php

namespace App\Http\Requests\Family;

use App\Models\Device;
use App\Models\Member;
use App\Models\User;
use App\Support\MemberColors;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Validator;

/**
 * Add or edit a family member. The family always comes from the logged-in user, never from the form.
 */
class SaveMemberRequest extends FormRequest
{
    public function authorize(): bool
    {
        $user = $this->user();

        if ($user === null || ! $user->canUseFamilyArea()) {
            return false;
        }

        // Another family's member, or (for a member login) another member: 403 before any form check.
        // Only the owner can give someone a login.
        if ($this->filled('login_email') && ! $user->hasOwnerRights()) {
            return false;
        }

        $member = $this->route('member');

        return $member instanceof Member ? $user->can('update', $member) : $user->can('create', Member::class);
    }

    protected function prepareForValidation(): void
    {
        $this->merge([
            'color' => strtolower((string) $this->input('color', MemberColors::DEFAULT)),
            'device_id' => $this->input('device_id') ?: null,
            'login_email' => strtolower(trim((string) $this->input('login_email'))) ?: null,
            'login_password' => $this->input('login_password') ?: null,
        ]);
    }

    /**
     * The owner asked for a login together with this member.
     */
    public function wantsLogin(): bool
    {
        return $this->filled('login_email');
    }

    public function isDiabetic(): bool
    {
        return $this->boolean('diabetic');
    }

    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'relation' => ['nullable', 'string', 'max:40'],
            'age' => ['nullable', 'integer', 'between:0,120'],
            'color' => ['required', 'regex:/^#[0-9a-f]{6}$/'],
            'diabetic' => ['nullable', 'boolean'],
            'diabetes_type' => [Rule::requiredIf($this->isDiabetic()), 'nullable', Rule::in(Member::DIABETES_TYPES)],
            'glucose_low' => ['nullable', 'integer', 'between:40,120'],
            'glucose_high' => ['nullable', 'integer', 'between:100,400'],
            'notes' => ['nullable', 'string', 'max:2000'],
            'device_id' => ['nullable', 'integer', Rule::exists('devices', 'id')->where('family_id', $this->user()->currentFamilyId())],
            // Optional: the person's own login (sees and manages only this member).
            'login_email' => ['nullable', 'email', 'max:255', 'not_regex:/[\x00-\x1F\x7F]/', 'unique:users,email'],
            'login_password' => ['nullable', 'string', 'min:8', 'max:100'],
        ];
    }

    /**
     * @return array<int, callable>
     */
    public function after(): array
    {
        return [
            function (Validator $validator) {
                if ($validator->errors()->isNotEmpty()) {
                    return;
                }

                $current = $this->route('member');
                if ($this->wantsLogin() && $current instanceof Member && User::query()->where('member_id', $current->id)->exists()) {
                    $validator->errors()->add('login_email', 'This person already has a login. Manage it under Family logins.');
                }

                if ($this->isDiabetic()) {
                    $low = (int) ($this->input('glucose_low') ?: 70);
                    $high = (int) ($this->input('glucose_high') ?: 180);

                    if ($low >= $high) {
                        $validator->errors()->add('glucose_high', 'The high target must be more than the low target.');
                    }
                }

                if ($this->input('device_id') !== null) {
                    $device = Device::query()->find($this->input('device_id'));
                    $current = $this->route('member');

                    if ($device !== null && $device->member_id !== null && $device->member_id !== $current?->id) {
                        $validator->errors()->add('device_id', 'That box already belongs to another member.');
                    }
                }
            },
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'name.required' => 'Please type the name.',
            'age.integer' => 'Please type the age as a number.',
            'age.between' => 'Please type an age between 0 and 120.',
            'color.regex' => 'Please pick one of the colours.',
            'diabetes_type.required' => 'Please choose the type of diabetes.',
            'diabetes_type.in' => 'Please choose the type of diabetes from the list.',
            'glucose_low.between' => 'The low target should be between 40 and 120 mg/dL.',
            'glucose_high.between' => 'The high target should be between 100 and 400 mg/dL.',
            'device_id.exists' => 'Please choose one of your family\'s boxes.',
            'login_email.email' => 'That does not look like an email address.',
            'login_email.unique' => 'A login with this email already exists. Use a different email.',
            'login_password.min' => 'The temporary password needs at least 8 characters (or leave it empty to make one).',
        ];
    }
}
