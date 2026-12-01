<?php

namespace Tests\Feature;

use App\Models\Family;
use App\Models\Member;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Phase 18b on the website: the owner gives a person their own login in the member form.
 */
class MemberLoginTogetherWebTest extends TestCase
{
    use RefreshDatabase;

    private Family $family;

    private User $owner;

    private User $relative;

    private Member $mine;

    protected function setUp(): void
    {
        parent::setUp();

        $this->family = Family::factory()->create(['name' => 'Rahman Family']);
        $this->owner = User::factory()->owner($this->family)->create(['email' => 'owner@x.test']);
        $this->relative = User::factory()->familyUser($this->family)->create(['email' => 'relative@x.test']);
        $this->mine = Member::factory()->create(['family_id' => $this->family->id, 'name' => 'Rahim']);
    }

    private function form(array $extra = []): array
    {
        return $extra + ['name' => 'Karim', 'relation' => 'father', 'color' => '#2563eb'];
    }

    public function test_the_login_section_is_shown_to_the_owner_only(): void
    {
        $this->actingAs($this->owner)->get('/members/create')->assertOk()
            ->assertSee('Their own login')->assertSee('name="login_email"', false);
        $this->actingAs($this->owner)->get("/members/{$this->mine->id}/edit")->assertOk()->assertSee('name="login_email"', false);

        $this->actingAs($this->relative)->get('/members/create')->assertOk()
            ->assertDontSee('Their own login')->assertDontSee('name="login_email"', false);

        $memberLogin = User::factory()->memberLogin($this->mine)->create();
        $this->actingAs($memberLogin)->get("/members/{$this->mine->id}/edit")->assertOk()->assertDontSee('name="login_email"', false);
    }

    public function test_adding_a_member_with_a_login_shows_the_credentials_card_once(): void
    {
        $response = $this->actingAs($this->owner)->post('/members', $this->form([
            'login_email' => 'karim@x.test',
            'login_password' => 'Temp-Pass-123',
        ]));

        $response->assertRedirect('/members');
        $karim = Member::query()->where('name', 'Karim')->firstOrFail();
        $login = User::query()->where('email', 'karim@x.test')->firstOrFail();
        $this->assertSame($karim->id, $login->member_id);
        $this->assertTrue($login->must_change_password);

        $page = $this->get('/members')->assertOk()
            ->assertSee('Login details - shown only once')
            ->assertSee('karim@x.test')
            ->assertSee('Temp-Pass-123');

        $page->assertSee('Karim was added.');
        // Gone after the next page load.
        $this->get('/members')->assertDontSee('Temp-Pass-123');
    }

    public function test_without_an_email_no_login_is_made(): void
    {
        $this->actingAs($this->owner)->post('/members', $this->form())->assertRedirect('/members');

        $this->assertSame(0, User::query()->whereNotNull('member_id')->count());
        $this->get('/members')->assertDontSee('shown only once');
    }

    public function test_bad_member_data_makes_no_login(): void
    {
        $this->actingAs($this->owner)->from('/members/create')
            ->post('/members', ['name' => '', 'color' => '#2563eb', 'login_email' => 'karim@x.test'])
            ->assertRedirect('/members/create')
            ->assertSessionHasErrors('name');

        $this->assertSame(0, User::query()->where('email', 'karim@x.test')->count());
    }

    public function test_a_used_email_or_a_non_owner_is_refused(): void
    {
        $this->actingAs($this->owner)->from('/members/create')
            ->post('/members', $this->form(['login_email' => 'relative@x.test']))
            ->assertSessionHasErrors('login_email');
        $this->assertSame(0, Member::query()->where('name', 'Karim')->count());

        $this->actingAs($this->relative)->post('/members', $this->form(['login_email' => 'karim@x.test']))->assertForbidden();
        $this->assertSame(0, Member::query()->where('name', 'Karim')->count());
    }

    public function test_editing_adds_a_login_once_and_then_shows_it(): void
    {
        $this->actingAs($this->owner)->put("/members/{$this->mine->id}", $this->form(['name' => 'Rahim', 'login_email' => 'rahim.own@x.test']))
            ->assertRedirect('/members');
        $this->get('/members')->assertSee('shown only once')->assertSee('rahim.own@x.test');

        // Now the form shows the login instead of the fields; a second try is refused.
        $this->get("/members/{$this->mine->id}/edit")->assertOk()
            ->assertSee('rahim.own@x.test')->assertSee('Family logins')->assertDontSee('name="login_email"', false);

        $this->from("/members/{$this->mine->id}/edit")
            ->put("/members/{$this->mine->id}", $this->form(['name' => 'Rahim', 'login_email' => 'again@x.test']))
            ->assertSessionHasErrors('login_email');
        $this->assertSame(1, User::query()->where('member_id', $this->mine->id)->count());
    }

    public function test_an_admin_never_gets_here(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)->post('/members', $this->form(['login_email' => 'karim@x.test']))->assertForbidden();
        $this->assertSame(0, User::query()->where('email', 'karim@x.test')->count());
    }
}
