<?php

namespace Tests\Feature\Api\V1;

use App\Models\ActivityLog;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class LoginsApiTest extends ApiTestCase
{
    public function test_the_owner_sees_the_family_logins_owner_first(): void
    {
        $this->api('GET', '/logins')
            ->assertOk()
            ->assertJsonCount(2)
            ->assertJsonPath('0.is_owner', true)
            ->assertJsonPath('1.email', 'relative@x.test')
            ->assertJsonStructure(['0' => ['id', 'name', 'email', 'role', 'is_owner', 'active', 'must_change_password', 'created_at']]);
    }

    public function test_a_relative_cannot_manage_logins(): void
    {
        $this->api('GET', '/logins', [], $this->relative)->assertForbidden();
        $this->api('POST', '/logins', ['name' => 'X', 'email' => 'x@x.test'], $this->relative)->assertForbidden();
        $this->api('PATCH', '/logins/'.$this->owner->id.'/toggle', [], $this->relative)->assertForbidden();
    }

    public function test_the_owner_makes_a_login_and_gets_the_temporary_password_once(): void
    {
        $response = $this->api('POST', '/logins', ['name' => 'Rina', 'email' => ' Rina@X.test ']);

        $response->assertCreated()
            ->assertJsonPath('login.email', 'rina@x.test')
            ->assertJsonPath('login.role', 'family_user')
            ->assertJsonPath('login.must_change_password', true);

        $user = User::query()->where('email', 'rina@x.test')->sole();
        $this->assertSame($this->family->id, $user->family_id);
        $this->assertTrue(Hash::check($response->json('temporary_password'), $user->password));
        $this->assertStringContainsString($response->json('temporary_password'), $response->json('message'));

        $this->api('POST', '/logins', ['name' => 'Rina', 'email' => 'rina@x.test'])
            ->assertStatus(422)
            ->assertJsonPath('errors.email.0', 'A login with this email already exists. Use a different email.');
    }

    public function test_switch_off_and_new_password_end_the_relatives_app_login(): void
    {
        $this->api('GET', '/board', [], $this->relative)->assertOk();

        $this->api('PATCH', '/logins/'.$this->relative->id.'/toggle')->assertOk()->assertJsonPath('active', false);
        $this->assertSame(0, $this->relative->tokens()->count());
        $this->assertTrue(ActivityLog::query()->where('action', 'login.disabled')->exists());

        $this->api('PATCH', '/logins/'.$this->relative->id.'/toggle')->assertOk()->assertJsonPath('active', true);

        $this->relative->createToken('stale');
        $reset = $this->api('POST', '/logins/'.$this->relative->id.'/reset-password')->assertOk();
        $reset->assertJsonPath('login.must_change_password', true);
        $this->assertSame(0, $this->relative->tokens()->count());
        $this->assertTrue(Hash::check($reset->json('temporary_password'), $this->relative->fresh()->password));
    }

    public function test_the_owner_cannot_touch_their_own_or_another_familys_login(): void
    {
        $this->api('PATCH', '/logins/'.$this->owner->id.'/toggle')->assertForbidden();
        $this->api('POST', '/logins/'.$this->otherOwner->id.'/reset-password')->assertForbidden();
    }
}
