<?php

namespace Tests\Feature\Api\V1;

use App\Models\ActivityLog;
use App\Models\Member;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

/**
 * Phase 18b in the app API: the owner gives a person their own login in the same call that adds or edits the member.
 */
class MemberLoginTogetherApiTest extends ApiTestCase
{
    private function body(array $extra = []): array
    {
        return $extra + ['name' => 'Karim', 'relation' => 'father', 'color' => '#2563eb', 'type' => 'general'];
    }

    public function test_the_owner_adds_a_member_and_a_login_in_one_call(): void
    {
        $response = $this->api('POST', '/members', $this->body([
            'login_email' => 'Karim@X.test ',
            'login_password' => 'Temp-Pass-123',
        ]))->assertCreated();

        $response->assertJsonPath('name', 'Karim')
            ->assertJsonPath('login.email', 'karim@x.test')
            ->assertJsonPath('login.active', true)
            ->assertJsonPath('login.must_change_password', true)
            ->assertJsonPath('new_login.temporary_password', 'Temp-Pass-123')
            ->assertJsonPath('new_login.login.email', 'karim@x.test')
            ->assertJsonPath('new_login.login.member.name', 'Karim');
        $this->assertStringContainsString('Temporary password: Temp-Pass-123', $response->json('new_login.message'));

        $member = Member::query()->where('name', 'Karim')->firstOrFail();
        $login = User::query()->where('email', 'karim@x.test')->firstOrFail();
        $this->assertSame($member->id, $login->member_id);
        $this->assertSame($this->family->id, $login->family_id);
        $this->assertSame('Karim', $login->name);
        $this->assertSame(User::ROLE_FAMILY_USER, $login->role);
        $this->assertTrue(ActivityLog::query()->where('action', 'login.created')->exists());
    }

    public function test_the_new_login_works_and_sees_only_that_member(): void
    {
        $this->api('POST', '/members', $this->body(['login_email' => 'karim@x.test', 'login_password' => 'Temp-Pass-123']))->assertCreated();
        $karim = Member::query()->where('name', 'Karim')->firstOrFail();

        $login = $this->guest('POST', '/auth/login', ['email' => 'karim@x.test', 'password' => 'Temp-Pass-123'])
            ->assertOk()
            ->assertJsonPath('user.member_id', $karim->id);

        // Temporary password first (the existing rule), then it sees only Karim.
        $user = User::query()->where('email', 'karim@x.test')->firstOrFail();
        $user->forceFill(['must_change_password' => false])->save();

        $this->api('GET', '/members', [], $user)->assertOk()->assertJsonCount(1)->assertJsonPath('0.id', $karim->id);
        $this->api('GET', "/members/{$this->member->id}", [], $user)->assertForbidden();
        $this->assertNotEmpty($login->json('token'));
    }

    public function test_a_password_is_made_when_none_is_given(): void
    {
        $response = $this->api('POST', '/members', $this->body(['login_email' => 'karim@x.test']))->assertCreated();

        $password = $response->json('new_login.temporary_password');
        $this->assertGreaterThanOrEqual(8, strlen($password));
        $this->assertTrue(Hash::check($password, User::query()->where('email', 'karim@x.test')->value('password')));
    }

    public function test_without_a_login_email_nothing_changes_and_login_is_null(): void
    {
        $response = $this->api('POST', '/members', $this->body())->assertCreated()
            ->assertJsonPath('login', null);

        $this->assertArrayNotHasKey('new_login', $response->json());
        $this->assertSame(0, User::query()->whereNotNull('member_id')->count());

        // An empty email string is "no login" too.
        $this->api('POST', '/members', $this->body(['name' => 'Nadia', 'login_email' => '', 'login_password' => '']))->assertCreated();
        $this->assertSame(0, User::query()->whereNotNull('member_id')->count());
    }

    public function test_only_the_owner_may_send_a_login(): void
    {
        $this->api('POST', '/members', $this->body(['login_email' => 'karim@x.test']), $this->relative)->assertForbidden();
        $this->assertSame(0, Member::query()->where('name', 'Karim')->count());

        $this->api('PUT', "/members/{$this->member->id}", $this->body(['name' => 'Rahim', 'login_email' => 'r@x.test']), $this->relative)->assertForbidden();
        $this->assertSame(0, User::query()->where('email', 'r@x.test')->count());

        // Without the login fields a whole-family login still adds members.
        $this->api('POST', '/members', $this->body(), $this->relative)->assertCreated();
    }

    public function test_a_member_login_cannot_give_a_login_either(): void
    {
        $memberLogin = User::factory()->memberLogin($this->member)->create();

        $this->api('PUT', "/members/{$this->member->id}", $this->body(['name' => 'Rahim', 'login_email' => 'third@x.test']), $memberLogin)->assertForbidden();
        $this->assertSame(0, User::query()->where('email', 'third@x.test')->count());
    }

    public function test_a_used_email_is_refused_and_nothing_is_created(): void
    {
        $this->api('POST', '/members', $this->body(['login_email' => 'owner@x.test']))
            ->assertStatus(422)
            ->assertJsonValidationErrors('login_email');

        $this->assertSame(0, Member::query()->where('name', 'Karim')->count());
    }

    public function test_bad_member_data_creates_no_login(): void
    {
        $this->api('POST', '/members', ['name' => '', 'color' => '#2563eb', 'login_email' => 'karim@x.test'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('name');

        $this->assertSame(0, User::query()->where('email', 'karim@x.test')->count());
    }

    public function test_login_fields_are_validated(): void
    {
        $this->api('POST', '/members', $this->body(['login_email' => 'not-an-email']))
            ->assertStatus(422)->assertJsonValidationErrors('login_email');

        $this->api('POST', '/members', $this->body(['login_email' => 'karim@x.test', 'login_password' => 'short']))
            ->assertStatus(422)->assertJsonValidationErrors('login_password');

        $this->api('POST', '/members', $this->body(['login_email' => "karim@x.test\r\nBcc: x@y.z"]))
            ->assertStatus(422)->assertJsonValidationErrors('login_email');

        $this->assertSame(0, Member::query()->where('name', 'Karim')->count());
    }

    public function test_editing_adds_a_login_once(): void
    {
        $response = $this->api('PUT', "/members/{$this->member->id}", $this->body(['name' => 'Rahim', 'login_email' => 'rahim.own@x.test']))
            ->assertOk()
            ->assertJsonPath('login.email', 'rahim.own@x.test')
            ->assertJsonPath('new_login.login.email', 'rahim.own@x.test');
        $this->assertNotEmpty($response->json('new_login.temporary_password'));

        // Second time: the member already has a login.
        $this->api('PUT', "/members/{$this->member->id}", $this->body(['name' => 'Rahim', 'login_email' => 'again@x.test']))
            ->assertStatus(422)->assertJsonValidationErrors('login_email');
        $this->assertSame(1, User::query()->where('member_id', $this->member->id)->count());

        // Saving the member without the login fields keeps the login and sends no new password.
        $plain = $this->api('PUT', "/members/{$this->member->id}", $this->body(['name' => 'Rahim R']))->assertOk()
            ->assertJsonPath('login.email', 'rahim.own@x.test');
        $this->assertArrayNotHasKey('new_login', $plain->json());
    }

    public function test_every_member_json_has_the_login_for_the_owner_and_null_for_others(): void
    {
        $this->api('POST', '/members', $this->body(['login_email' => 'karim@x.test']))->assertCreated();
        $karim = Member::query()->where('name', 'Karim')->firstOrFail();
        $login = User::query()->where('email', 'karim@x.test')->firstOrFail();
        $login->forceFill(['must_change_password' => false, 'active' => false])->save();

        $list = $this->api('GET', '/members')->assertOk()->json();
        $byId = collect($list)->keyBy('id');
        $this->assertSame('karim@x.test', $byId[$karim->id]['login']['email']);
        $this->assertFalse($byId[$karim->id]['login']['active']);
        $this->assertNull($byId[$this->member->id]['login']);

        $this->api('GET', "/members/{$karim->id}")->assertJsonPath('login.email', 'karim@x.test');

        // A whole-family login gets null, a member login gets null, and the board / medicines pages agree.
        $this->api('GET', "/members/{$karim->id}", [], $this->relative)->assertOk()->assertJsonPath('login', null);
        $login->forceFill(['active' => true])->save();
        $this->api('GET', '/members', [], $login)->assertOk()->assertJsonPath('0.login', null);
        $this->api('GET', '/board')->assertOk();
    }
}
