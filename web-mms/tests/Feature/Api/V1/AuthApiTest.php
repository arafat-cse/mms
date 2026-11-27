<?php

namespace Tests\Feature\Api\V1;

use App\Models\User;
use App\Services\FamilyProvisioner;
use Laravel\Sanctum\PersonalAccessToken;

class AuthApiTest extends ApiTestCase
{
    public function test_a_family_login_gets_a_token_user_and_family(): void
    {
        $response = $this->guest('POST', '/auth/login', [
            'email' => ' OWNER@x.test ', 'password' => 'password', 'device_name' => 'Pixel 8',
        ]);

        $response->assertOk()
            ->assertJsonStructure([
                'token',
                'user' => ['id', 'name', 'email', 'role', 'is_owner', 'must_change_password'],
                'family' => ['id', 'name', 'has_diabetic_member'],
            ])
            ->assertJsonPath('user.is_owner', true)
            ->assertJsonPath('family.name', 'Rahman Family');

        $this->assertSame('Pixel 8', PersonalAccessToken::query()->sole()->name);

        $this->app['auth']->forgetGuards();
        $this->getJson('/api/v1/me', ['Authorization' => 'Bearer '.$response->json('token')])
            ->assertOk()
            ->assertJsonPath('user.email', 'owner@x.test');
    }

    public function test_wrong_password_unknown_email_and_company_login_get_the_same_neutral_error(): void
    {
        $admin = User::factory()->superAdmin()->create(['email' => 'admin@x.test']);

        foreach ([
            ['owner@x.test', 'wrong'],
            ['nobody@x.test', 'password'],
            [$admin->email, 'password'],
        ] as [$email, $password]) {
            $this->guest('POST', '/auth/login', ['email' => $email, 'password' => $password])
                ->assertStatus(422)
                ->assertJsonPath('errors.email.0', 'Wrong email or password.');
        }

        $this->assertSame(0, PersonalAccessToken::query()->count());
    }

    public function test_login_needs_email_and_password(): void
    {
        $this->guest('POST', '/auth/login', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['email', 'password']);
    }

    public function test_switched_off_login_or_family_cannot_log_in(): void
    {
        $this->relative->update(['active' => false]);
        $this->guest('POST', '/auth/login', ['email' => 'relative@x.test', 'password' => 'password'])
            ->assertStatus(422)
            ->assertJsonPath('errors.email.0', 'This login is switched off. Please contact support.');

        $this->family->update(['active' => false]);
        $this->guest('POST', '/auth/login', ['email' => 'owner@x.test', 'password' => 'password'])
            ->assertStatus(422)
            ->assertJsonPath('errors.email.0', 'This family account is switched off. Please contact support.');
    }

    public function test_login_is_rate_limited_after_five_wrong_tries(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->guest('POST', '/auth/login', ['email' => 'owner@x.test', 'password' => 'wrong'])->assertStatus(422);
        }

        $this->guest('POST', '/auth/login', ['email' => 'owner@x.test', 'password' => 'password'])
            ->assertStatus(422)
            ->assertJsonPath('errors.email.0', fn (string $text) => str_starts_with($text, 'Too many tries.'));
    }

    public function test_no_token_or_a_bad_token_is_401(): void
    {
        $this->guest('GET', '/board')->assertStatus(401)->assertJsonPath('message', 'Unauthenticated.');

        $this->getJson('/api/v1/board', ['Authorization' => 'Bearer 1|nonsense'])->assertStatus(401);
    }

    public function test_logout_deletes_only_the_current_token(): void
    {
        $this->api('GET', '/me')->assertOk();
        $other = $this->owner->createToken('tablet');

        $this->api('POST', '/auth/logout')->assertNoContent();

        $this->assertSame([$other->accessToken->id], $this->owner->tokens()->pluck('id')->all());
        $this->api('GET', '/me')->assertStatus(401);
    }

    public function test_a_company_token_is_refused(): void
    {
        $admin = User::factory()->superAdmin()->create();

        $this->api('GET', '/me', [], $admin)->assertForbidden();
    }

    public function test_temporary_password_allows_only_me_password_and_logout(): void
    {
        $this->relative->update(['must_change_password' => true]);

        $this->api('GET', '/board', [], $this->relative)
            ->assertForbidden()
            ->assertJsonPath('code', 'must_change_password');
        $this->api('PUT', '/me', ['name' => 'X'], $this->relative)->assertForbidden();

        $this->api('GET', '/me', [], $this->relative)->assertOk()->assertJsonPath('user.must_change_password', true);

        $this->api('PUT', '/me/password', [
            'current_password' => 'password',
            'password' => 'new-secret-1',
            'password_confirmation' => 'new-secret-1',
        ], $this->relative)->assertNoContent();

        $this->assertFalse($this->relative->fresh()->must_change_password);
        $this->api('GET', '/board', [], $this->relative)->assertOk();
    }

    public function test_changing_the_password_keeps_this_app_and_logs_out_the_others(): void
    {
        $this->api('GET', '/me')->assertOk();
        $this->owner->createToken('old tablet');

        $this->api('PUT', '/me/password', [
            'current_password' => 'password',
            'password' => 'new-secret-1',
            'password_confirmation' => 'new-secret-1',
        ])->assertNoContent();

        $this->assertSame(1, $this->owner->tokens()->count());
        $this->api('GET', '/board')->assertOk();
    }

    public function test_password_change_uses_the_website_rules(): void
    {
        $this->api('PUT', '/me/password', [
            'current_password' => 'wrong',
            'password' => 'short',
            'password_confirmation' => 'other',
        ])->assertStatus(422)
            ->assertJsonPath('errors.current_password.0', 'Your current password is not correct.')
            ->assertJsonValidationErrors(['password']);
    }

    public function test_a_new_password_from_the_website_or_the_owner_ends_old_app_logins(): void
    {
        $this->api('GET', '/board', [], $this->relative)->assertOk();

        app(FamilyProvisioner::class)->resetPassword($this->relative);

        $this->api('GET', '/board', [], $this->relative)
            ->assertStatus(401)
            ->assertJsonPath('code', 'password_changed');
        $this->assertSame(0, $this->relative->tokens()->count());
    }

    public function test_switching_off_the_login_or_the_family_ends_app_logins(): void
    {
        $this->api('GET', '/board', [], $this->relative)->assertOk();
        $this->api('GET', '/board')->assertOk();

        $this->relative->update(['active' => false]);
        $this->api('GET', '/board', [], $this->relative)
            ->assertStatus(401)
            ->assertJsonPath('code', 'account_disabled');
        $this->assertSame(0, $this->relative->tokens()->count());

        $this->family->update(['active' => false]);
        $this->api('GET', '/me')
            ->assertStatus(401)
            ->assertJsonPath('code', 'account_disabled')
            ->assertJsonPath('message', 'This family account is switched off. Please contact support.');
    }

    public function test_change_my_name(): void
    {
        $this->api('PUT', '/me', ['name' => '  Karim  '])->assertOk()->assertJsonPath('user.name', 'Karim');
        $this->api('PUT', '/me', ['name' => ''])->assertStatus(422)->assertJsonPath('errors.name.0', 'Please type your name.');
    }

    public function test_missing_records_are_a_short_json_404(): void
    {
        $this->api('GET', '/members/999999')->assertNotFound()->assertExactJson(['message' => 'Not found.']);
    }
}
