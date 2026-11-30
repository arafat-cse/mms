<?php

namespace Tests\Feature;

use App\Models\Device;
use App\Models\Family;
use App\Models\GlucoseReading;
use App\Models\Medicine;
use App\Models\Member;
use App\Models\RegistrationRequest;
use App\Models\Schedule;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/**
 * Phase 18: who sees what. Member logins see only their own member, the company (super admin and admin)
 * never sees family data, an admin may look and create but never change or delete.
 */
class RolesTest extends TestCase
{
    use RefreshDatabase;

    private Family $family;

    private User $owner;

    private Member $mine;

    private Member $sister;

    private Device $myBox;

    private Device $sisterBox;

    private User $memberLogin;

    private Medicine $myMedicine;

    private Medicine $sisterMedicine;

    protected function setUp(): void
    {
        parent::setUp();

        $this->family = Family::factory()->create(['name' => 'Rahman Family']);
        $this->owner = User::factory()->owner($this->family)->create();
        $this->mine = Member::factory()->diabetic()->create(['family_id' => $this->family->id, 'name' => 'Abba Rahim']);
        $this->sister = Member::factory()->diabetic()->create(['family_id' => $this->family->id, 'name' => 'Sister Salma']);
        $this->myBox = Device::factory()->forMember($this->mine)->online()->create(['serial' => 'SMMS-0101']);
        $this->sisterBox = Device::factory()->forMember($this->sister)->online()->create(['serial' => 'SMMS-0102']);
        $this->memberLogin = User::factory()->memberLogin($this->mine)->create(['email' => 'abba@example.test']);
        $this->myMedicine = Medicine::factory()->create(['member_id' => $this->mine->id, 'name' => 'MyPill']);
        $this->sisterMedicine = Medicine::factory()->create(['member_id' => $this->sister->id, 'name' => 'SisterPill']);
    }

    // ---- member login: only its own member ----------------------------------------------------

    public function test_a_member_login_sees_only_its_own_member_on_every_list(): void
    {
        $this->actingAs($this->memberLogin);

        foreach (['/dashboard', '/members', '/medicines', '/boxes', '/history', "/diabetes/{$this->mine->id}"] as $url) {
            $this->get($url)->assertOk()->assertSee('Abba Rahim')->assertDontSee('Sister Salma');
        }

        // Only one diabetic member to see: the diabetes list goes straight to it.
        $this->get('/diabetes')->assertRedirect("/diabetes/{$this->mine->id}");

        $this->get('/medicines')->assertSee('MyPill')->assertDontSee('SisterPill');
        $this->get('/boxes')->assertSee('SMMS-0101')->assertDontSee('SMMS-0102');
    }

    public function test_a_member_login_gets_403_for_every_page_of_another_member(): void
    {
        $this->actingAs($this->memberLogin);
        $schedule = Schedule::factory()->create(['medicine_id' => $this->sisterMedicine->id]);
        $reading = GlucoseReading::factory()->create(['member_id' => $this->sister->id]);

        foreach ([
            "/members/{$this->sister->id}/edit",
            "/medicines/{$this->sisterMedicine->id}/edit",
            "/medicines/{$this->sisterMedicine->id}/times/create",
            "/times/{$schedule->id}/edit",
            "/boxes/{$this->sisterBox->id}/edit",
            "/diabetes/{$this->sister->id}",
            "/diabetes/{$this->sister->id}/insulin",
            "/diabetes/{$this->sister->id}/glucose",
            "/diabetes/{$this->sister->id}/glucose/export",
            "/glucose/{$reading->id}/edit",
            "/history?member={$this->sister->id}",
            "/history/export?member={$this->sister->id}",
        ] as $url) {
            $this->get($url)->assertForbidden();
        }

        $this->patch("/medicines/{$this->sisterMedicine->id}/toggle")->assertForbidden();
        $this->delete("/medicines/{$this->sisterMedicine->id}")->assertForbidden();
        $this->post("/boxes/{$this->sisterBox->id}/test")->assertForbidden();
        $this->post("/diabetes/{$this->sister->id}/glucose", ['value_mgdl' => 120, 'context' => 'fasting', 'measured_at' => now()->format('Y-m-d\TH:i')])
            ->assertForbidden();
        $this->delete("/glucose/{$reading->id}")->assertForbidden();

        $this->assertTrue($this->sisterMedicine->fresh()->active);
        $this->assertNull($this->sisterBox->fresh()->pending_command);
        $this->assertSame(1, GlucoseReading::query()->where('member_id', $this->sister->id)->count());
    }

    public function test_a_member_login_manages_its_own_member(): void
    {
        $this->actingAs($this->memberLogin);

        foreach ([
            "/members/{$this->mine->id}/edit",
            "/medicines/{$this->myMedicine->id}/edit",
            "/boxes/{$this->myBox->id}/edit",
            "/diabetes/{$this->mine->id}",
            "/diabetes/{$this->mine->id}/glucose",
        ] as $url) {
            $this->get($url)->assertOk();
        }

        $this->patch("/medicines/{$this->myMedicine->id}/toggle")->assertRedirect();
        $this->assertFalse($this->myMedicine->fresh()->active);

        $this->post("/boxes/{$this->myBox->id}/test")->assertRedirect();
        $this->assertSame('test', $this->myBox->fresh()->pending_command);

        $this->post("/diabetes/{$this->mine->id}/glucose", ['value_mgdl' => 140, 'context' => 'fasting', 'measured_at' => now()->format('Y-m-d\TH:i')])
            ->assertRedirect();
        $this->assertSame(1, GlucoseReading::query()->where('member_id', $this->mine->id)->count());

        // Editing the own member keeps the own box (a member login never gives or takes boxes).
        $this->put("/members/{$this->mine->id}", ['name' => 'Abba', 'color' => '#006699'])->assertRedirect('/members');
        $this->assertSame('Abba', $this->mine->fresh()->name);
        $this->assertSame($this->mine->id, $this->myBox->fresh()->member_id);
    }

    public function test_a_member_login_cannot_add_or_delete_members_make_logins_or_move_boxes(): void
    {
        $this->actingAs($this->memberLogin);
        $free = Device::factory()->create(['family_id' => $this->family->id, 'member_id' => null]);

        $this->get('/members/create')->assertForbidden();
        $this->post('/members', ['name' => 'New', 'color' => '#006699'])->assertForbidden();
        $this->delete("/members/{$this->mine->id}")->assertForbidden();
        $this->get('/logins')->assertForbidden();
        $this->get('/logins/create')->assertForbidden();
        $this->post('/logins', ['name' => 'X', 'email' => 'x@example.test'])->assertForbidden();
        $this->patch("/boxes/{$free->id}/assign", ['member_id' => $this->mine->id])->assertForbidden();
        $this->patch("/boxes/{$this->myBox->id}/unassign")->assertForbidden();

        $this->assertSame(2, Member::query()->where('family_id', $this->family->id)->count());
        $this->assertNull($free->fresh()->member_id);
        $this->assertSame($this->mine->id, $this->myBox->fresh()->member_id);
        $this->get('/dashboard')->assertDontSee('Family logins');
    }

    public function test_the_owner_still_sees_every_member(): void
    {
        $this->actingAs($this->owner)->get('/dashboard')->assertSee('Abba Rahim')->assertSee('Sister Salma');
        $this->actingAs($this->owner)->get("/members/{$this->sister->id}/edit")->assertOk();
    }

    // ---- making member logins ---------------------------------------------------------------

    public function test_the_owner_makes_a_login_for_one_member_or_for_the_whole_family(): void
    {
        $this->actingAs($this->owner)->get('/logins/create')
            ->assertOk()->assertSee('The whole family')->assertSee('Only Sister Salma');

        $this->post('/logins', ['name' => 'Salma', 'email' => 'salma@example.test', 'password' => 'Temp-Pass-123', 'member_id' => $this->sister->id])
            ->assertRedirect('/logins');
        $this->post('/logins', ['name' => 'Karim', 'email' => 'karim@example.test', 'password' => 'Temp-Pass-123', 'member_id' => ''])
            ->assertRedirect('/logins');

        $salma = User::query()->where('email', 'salma@example.test')->firstOrFail();
        $this->assertSame($this->sister->id, $salma->member_id);
        $this->assertSame(User::ROLE_FAMILY_USER, $salma->role);
        $this->assertNull(User::query()->where('email', 'karim@example.test')->value('member_id'));

        $this->get('/logins')->assertSee('Only Sister Salma')->assertSee('Whole family');
    }

    public function test_a_member_of_another_family_cannot_be_chosen(): void
    {
        $stranger = Member::factory()->create();

        $this->actingAs($this->owner)
            ->post('/logins', ['name' => 'X', 'email' => 'x@example.test', 'password' => 'Temp-Pass-123', 'member_id' => $stranger->id])
            ->assertSessionHasErrors('member_id');
        $this->assertDatabaseMissing('users', ['email' => 'x@example.test']);
    }

    public function test_deleting_the_member_switches_its_login_off_for_good(): void
    {
        $this->actingAs($this->owner)->delete("/members/{$this->mine->id}")->assertRedirect('/members');

        $login = $this->memberLogin->fresh();
        $this->assertFalse($login->active);
        // The member id stays: switching the login on again never turns it into a whole-family login.
        $this->assertSame($this->mine->id, $login->member_id);

        $this->actingAs($this->owner)->patch("/logins/{$login->id}/toggle");
        $this->actingAs($login->fresh())->get('/dashboard')->assertOk()->assertDontSee('Sister Salma');
    }

    // ---- the company never sees family data -------------------------------------------------

    public function test_super_admin_and_admin_never_reach_family_data(): void
    {
        foreach ([User::factory()->superAdmin()->create(), User::factory()->admin()->create()] as $company) {
            $this->actingAs($company);

            foreach (['/dashboard', '/members', '/medicines', '/boxes', '/history', '/diabetes', '/logins',
                "/members/{$this->mine->id}/edit", "/medicines/{$this->myMedicine->id}/edit", "/diabetes/{$this->mine->id}/glucose"] as $url) {
                $this->get($url)->assertForbidden();
            }

            $this->patch("/medicines/{$this->myMedicine->id}/toggle")->assertForbidden();
            $this->get("/admin/families/{$this->family->id}")->assertOk()->assertDontSee('MyPill')->assertDontSee('Abba Rahim');
        }

        $this->assertTrue($this->myMedicine->fresh()->active);
    }

    // ---- admin: look and create only ---------------------------------------------------------

    public function test_an_admin_can_log_in_at_the_company_page_but_not_at_the_family_login(): void
    {
        User::factory()->admin()->create(['email' => 'staff@example.test', 'password' => Hash::make('Staff-Pass-123')]);

        $this->post('/login', ['email' => 'staff@example.test', 'password' => 'Staff-Pass-123'])->assertSessionHasErrors('email');
        $this->assertGuest();

        $this->post('/login/system/admin', ['email' => 'staff@example.test', 'password' => 'Staff-Pass-123'])->assertRedirect('/admin');
        $this->assertAuthenticated();
    }

    public function test_an_admin_sees_the_admin_pages_and_can_create(): void
    {
        $admin = User::factory()->admin()->create();
        $request = RegistrationRequest::factory()->create();
        $this->actingAs($admin);

        foreach (['/admin', '/admin/families', '/admin/families/create', "/admin/families/{$this->family->id}",
            '/admin/devices', '/admin/devices/create', "/admin/devices/{$this->myBox->id}", '/admin/requests',
            "/admin/requests/{$request->id}", '/admin/activity'] as $url) {
            $this->get($url)->assertOk();
        }

        $this->post('/admin/families', [
            'family_name' => 'New Family', 'owner_name' => 'Owner', 'owner_email' => 'new@example.test', 'password' => 'Temp-Pass-123',
        ])->assertRedirect();
        $this->assertDatabaseHas('families', ['name' => 'New Family']);

        $this->post('/admin/devices', ['serial' => 'SMMS-0900', 'name' => 'Box', 'slot_count' => 4])->assertRedirect();
        $this->assertDatabaseHas('devices', ['serial' => 'SMMS-0900']);

        $this->post("/admin/requests/{$request->id}/reject", ['reject_reason' => 'Outside our area.'])->assertRedirect();
        $this->assertSame('rejected', $request->fresh()->status);
    }

    public function test_an_admin_cannot_edit_delete_switch_reset_or_assign(): void
    {
        $admin = User::factory()->admin()->create();
        $other = User::factory()->admin()->create();
        $this->actingAs($admin);
        $family = $this->family;
        $box = $this->myBox;

        $this->get("/admin/families/{$family->id}/edit")->assertForbidden();
        $this->put("/admin/families/{$family->id}", ['family_name' => 'Changed', 'owner_name' => 'X', 'owner_email' => 'x@example.test'])->assertForbidden();
        $this->delete("/admin/families/{$family->id}", ['confirm_name' => 'Rahman Family'])->assertForbidden();
        $this->patch("/admin/families/{$family->id}/active")->assertForbidden();
        $this->post("/admin/families/{$family->id}/reset-password")->assertForbidden();
        $this->put("/admin/families/{$family->id}/wifi", ['wifi_ssid' => 'Home', 'wifi_password' => 'password123'])->assertForbidden();

        $this->get("/admin/devices/{$box->id}/edit")->assertForbidden();
        $this->put("/admin/devices/{$box->id}", ['name' => 'Changed', 'slot_count' => 4])->assertForbidden();
        $this->patch("/admin/devices/{$box->id}/assign", ['family_id' => ''])->assertForbidden();
        $this->post("/admin/devices/{$box->id}/regenerate-token")->assertForbidden();
        $this->post("/admin/devices/{$box->id}/test")->assertForbidden();
        $this->delete("/admin/devices/{$box->id}")->assertForbidden();

        $this->get('/admin/logins')->assertForbidden();
        $this->post('/admin/logins', ['name' => 'X', 'email' => 'y@example.test'])->assertForbidden();
        $this->patch("/admin/logins/{$other->id}/toggle")->assertForbidden();

        $this->assertSame('Rahman Family', $family->fresh()->name);
        $this->assertTrue($family->fresh()->active);
        $this->assertSame($family->id, $box->fresh()->family_id);
        $this->assertNull($box->fresh()->pending_command);
        $this->assertTrue($other->fresh()->active);
    }

    public function test_an_admin_does_not_see_edit_or_delete_buttons(): void
    {
        $this->actingAs(User::factory()->admin()->create());

        $this->get("/admin/families/{$this->family->id}")
            ->assertDontSee(route('admin.families.edit', $this->family), false)
            ->assertDontSee(route('admin.families.destroy', $this->family), false)
            ->assertDontSee(route('admin.families.toggle', $this->family), false);
        $this->get("/admin/devices/{$this->myBox->id}")
            ->assertDontSee(route('admin.devices.edit', $this->myBox), false)
            ->assertDontSee(route('admin.devices.destroy', $this->myBox), false);
        $this->get('/admin')->assertDontSee('Company logins');
    }

    // ---- super admin: company logins ---------------------------------------------------------

    public function test_the_super_admin_adds_switches_off_and_resets_an_admin(): void
    {
        $boss = User::factory()->superAdmin()->create(['name' => 'The Boss']);
        $this->actingAs($boss);

        $this->get('/admin/logins')->assertOk()->assertSee('The Boss')->assertSee('Super admin');
        $this->get('/admin/logins/create')->assertOk();

        $this->post('/admin/logins', ['name' => 'Staff One', 'email' => 'Staff@Example.test', 'password' => 'Temp-Pass-123'])
            ->assertRedirect('/admin/logins')
            ->assertSessionHas('credentials');

        $staff = User::query()->where('email', 'staff@example.test')->firstOrFail();
        $this->assertSame(User::ROLE_ADMIN, $staff->role);
        $this->assertNull($staff->family_id);
        $this->assertTrue($staff->must_change_password);

        $this->get('/admin/logins')->assertSee('Staff One')->assertSee('Admin');

        $this->patch("/admin/logins/{$staff->id}/toggle")->assertSessionHas('success');
        $this->assertFalse($staff->fresh()->active);

        $this->post("/admin/logins/{$staff->id}/reset-password")->assertSessionHas('credentials');
        $this->assertFalse(Hash::check('Temp-Pass-123', $staff->fresh()->password));

        // Super admin and family logins are not managed here.
        $this->patch("/admin/logins/{$boss->id}/toggle")->assertForbidden();
        $this->patch("/admin/logins/{$this->owner->id}/toggle")->assertForbidden();
        $this->assertTrue($boss->fresh()->active);
        $this->get('/admin/logins')->assertDontSee($this->owner->email);
    }

    public function test_the_console_command_makes_an_admin(): void
    {
        $this->artisan('smartmms:create-admin', ['email' => 'staff2@example.test', '--name' => 'Staff Two', '--password' => 'a-strong-pass-1', '--role' => 'admin'])
            ->assertSuccessful();

        $this->assertSame(User::ROLE_ADMIN, User::query()->where('email', 'staff2@example.test')->value('role'));

        $this->artisan('smartmms:create-admin', ['email' => 'x@example.test', '--name' => 'X', '--password' => 'a-strong-pass-1', '--role' => 'owner'])
            ->assertFailed();
    }

    // ---- families never see each other -------------------------------------------------------

    public function test_another_family_owner_gets_nothing_of_this_family(): void
    {
        $stranger = User::factory()->owner()->create();
        $this->actingAs($stranger);

        $this->get('/dashboard')->assertOk()->assertDontSee('Abba Rahim');
        $this->get("/members/{$this->mine->id}/edit")->assertForbidden();
        $this->get("/medicines/{$this->myMedicine->id}/edit")->assertForbidden();
        $this->get("/boxes/{$this->myBox->id}/edit")->assertForbidden();
        $this->patch("/logins/{$this->memberLogin->id}/toggle")->assertForbidden();
    }
}
