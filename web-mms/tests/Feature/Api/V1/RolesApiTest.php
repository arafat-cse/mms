<?php

namespace Tests\Feature\Api\V1;

use App\Models\Device;
use App\Models\GlucoseReading;
use App\Models\Medicine;
use App\Models\Member;
use App\Models\Schedule;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

/**
 * Phase 18 in the app API: a member login sees and manages only its own member,
 * the company never gets in, the owner makes member logins.
 */
class RolesApiTest extends ApiTestCase
{
    private Member $sister;

    private Device $sisterBox;

    private User $memberLogin;

    private Medicine $sisterMedicine;

    protected function setUp(): void
    {
        parent::setUp();

        $this->sister = Member::factory()->diabetic()->create(['family_id' => $this->family->id, 'name' => 'Sister Salma']);
        $this->sisterBox = Device::factory()->forMember($this->sister)->online()->create(['serial' => 'SMMS-0002']);
        $this->sisterMedicine = Medicine::factory()->create(['member_id' => $this->sister->id, 'name' => 'SisterPill']);
        $this->memberLogin = User::factory()->memberLogin($this->member)->create(['email' => 'rahim@x.test']);
    }

    public function test_me_says_which_member_the_login_is_for(): void
    {
        $this->api('GET', '/me', [], $this->memberLogin)
            ->assertOk()
            ->assertJsonPath('user.member_id', $this->member->id)
            ->assertJsonPath('user.member.id', $this->member->id)
            ->assertJsonPath('user.member.name', 'Rahim')
            ->assertJsonPath('user.member.color', '#006699')
            // Only the own member counts: Rahim is not diabetic, his sister is.
            ->assertJsonPath('family.has_diabetic_member', false);

        $this->api('GET', '/me')
            ->assertJsonPath('user.member_id', null)
            ->assertJsonPath('user.member', null)
            ->assertJsonPath('family.has_diabetic_member', true);
    }

    public function test_the_login_answer_has_the_member_too(): void
    {
        $this->memberLogin->forceFill(['password' => Hash::make('Rahim-Pass-123')])->save();

        $this->guest('POST', '/auth/login', ['email' => 'rahim@x.test', 'password' => 'Rahim-Pass-123'])
            ->assertOk()
            ->assertJsonPath('user.member_id', $this->member->id)
            ->assertJsonPath('family.has_diabetic_member', false);
    }

    public function test_lists_show_only_the_own_member(): void
    {
        $as = $this->memberLogin;

        $this->api('GET', '/members', [], $as)->assertOk()->assertJsonCount(1)->assertJsonPath('0.id', $this->member->id);
        $this->api('GET', '/board', [], $as)->assertOk()->assertJsonCount(1, 'members');
        $this->api('GET', '/boxes', [], $as)->assertOk()->assertJsonCount(1)->assertJsonPath('0.serial', 'SMMS-0001');
        $this->api('GET', '/diabetes', [], $as)->assertOk()->assertJsonCount(0);
        $this->assertStringNotContainsString('SisterPill', $this->api('GET', '/medicines', [], $as)->getContent());
        $this->assertStringNotContainsString('Sister Salma', $this->api('GET', '/history', [], $as)->getContent());
    }

    public function test_every_route_of_another_member_is_403(): void
    {
        $as = $this->memberLogin;
        $schedule = Schedule::factory()->create(['medicine_id' => $this->sisterMedicine->id]);
        $reading = GlucoseReading::factory()->create(['member_id' => $this->sister->id]);

        foreach ([
            ['GET', '/members/'.$this->sister->id],
            ['PUT', '/members/'.$this->sister->id],
            ['GET', '/members/form-options?member='.$this->sister->id],
            ['GET', '/members/'.$this->sister->id.'/compartments'],
            ['POST', '/members/'.$this->sister->id.'/prescription-scan'],
            ['GET', '/medicines?member='.$this->sister->id],
            ['GET', '/medicines/'.$this->sisterMedicine->id],
            ['PATCH', '/medicines/'.$this->sisterMedicine->id.'/toggle'],
            ['DELETE', '/medicines/'.$this->sisterMedicine->id],
            ['POST', '/medicines', ['member_id' => $this->sister->id]],
            ['PATCH', '/times/'.$schedule->id.'/toggle'],
            ['DELETE', '/times/'.$schedule->id],
            ['GET', '/boxes/'.$this->sisterBox->id],
            ['POST', '/boxes/'.$this->sisterBox->id.'/test'],
            ['GET', '/history?member='.$this->sister->id],
            ['GET', '/diabetes/'.$this->sister->id],
            ['GET', '/diabetes/'.$this->sister->id.'/glucose'],
            ['POST', '/diabetes/'.$this->sister->id.'/glucose', ['value_mgdl' => 120, 'context' => 'fasting']],
            ['DELETE', '/glucose/'.$reading->id],
        ] as $call) {
            $this->api($call[0], $call[1], $call[2] ?? [], $as)->assertForbidden();
        }

        $this->assertTrue($this->sisterMedicine->fresh()->active);
        $this->assertNotNull($schedule->fresh());
        $this->assertNull($this->sisterBox->fresh()->pending_command);
        $this->assertSame(1, GlucoseReading::query()->where('member_id', $this->sister->id)->count());
    }

    public function test_the_member_login_manages_its_own_member(): void
    {
        $as = $this->memberLogin;
        $medicine = Medicine::factory()->create(['member_id' => $this->member->id]);

        $this->api('GET', '/members/'.$this->member->id, [], $as)->assertOk();
        $this->api('GET', '/members/form-options?member='.$this->member->id, [], $as)
            ->assertOk()->assertJsonCount(1, 'free_boxes')->assertJsonPath('free_boxes.0.serial', 'SMMS-0001');
        $this->api('PATCH', '/medicines/'.$medicine->id.'/toggle', [], $as)->assertOk();
        $this->assertFalse($medicine->fresh()->active);

        $this->api('POST', '/boxes/'.$this->device->id.'/test', [], $as)->assertOk();
        $this->assertSame('test', $this->device->fresh()->pending_command);

        $this->api('PUT', '/members/'.$this->member->id, ['name' => 'Rahim Uddin', 'color' => '#006699'], $as)->assertOk();
        $this->assertSame('Rahim Uddin', $this->member->fresh()->name);
        $this->assertSame($this->member->id, $this->device->fresh()->member_id);
    }

    public function test_the_member_login_cannot_add_members_logins_or_move_boxes(): void
    {
        $as = $this->memberLogin;
        $free = Device::factory()->create(['family_id' => $this->family->id, 'member_id' => null]);

        $this->api('GET', '/members/form-options', [], $as)->assertForbidden();
        $this->api('POST', '/members', ['name' => 'New', 'color' => '#006699'], $as)->assertForbidden();
        $this->api('DELETE', '/members/'.$this->member->id, [], $as)->assertForbidden();
        $this->api('GET', '/logins', [], $as)->assertForbidden();
        $this->api('POST', '/logins', ['name' => 'X', 'email' => 'x@x.test'], $as)->assertForbidden();
        $this->api('PATCH', '/boxes/'.$free->id.'/assign', ['member_id' => $this->member->id], $as)->assertForbidden();
        $this->api('PATCH', '/boxes/'.$this->device->id.'/unassign', [], $as)->assertForbidden();

        $this->assertNull($free->fresh()->member_id);
        $this->assertSame($this->member->id, $this->device->fresh()->member_id);
    }

    public function test_the_owner_makes_a_member_login_through_the_app(): void
    {
        $this->api('POST', '/logins', ['name' => 'Salma', 'email' => 'salma@x.test', 'member_id' => $this->sister->id])
            ->assertCreated()
            ->assertJsonPath('login.member_id', $this->sister->id)
            ->assertJsonPath('login.member.name', 'Sister Salma');

        $this->api('POST', '/logins', ['name' => 'Karim', 'email' => 'karim@x.test'])
            ->assertCreated()
            ->assertJsonPath('login.member_id', null)
            ->assertJsonPath('login.member', null);

        $this->api('POST', '/logins', ['name' => 'Bad', 'email' => 'bad@x.test', 'member_id' => $this->otherMember->id])
            ->assertStatus(422)
            ->assertJsonValidationErrors('member_id');

        $logins = collect($this->api('GET', '/logins')->assertOk()->json());
        $this->assertSame($this->sister->id, $logins->firstWhere('email', 'salma@x.test')['member']['id']);
        $this->assertSame($this->member->id, $logins->firstWhere('email', 'rahim@x.test')['member_id']);
    }

    public function test_a_deleted_member_switches_its_login_off_and_ends_the_app(): void
    {
        $this->api('GET', '/board', [], $this->memberLogin)->assertOk();

        $this->api('DELETE', '/members/'.$this->member->id)->assertNoContent();

        $this->assertFalse($this->memberLogin->fresh()->active);
        // The app is logged out (401) or refused (403): either way nothing is shown.
        $this->assertContains($this->api('GET', '/board', [], $this->memberLogin)->status(), [401, 403]);
    }

    public function test_company_logins_never_get_into_the_app_api(): void
    {
        foreach ([User::factory()->superAdmin()->create(), User::factory()->admin()->create()] as $company) {
            $this->api('GET', '/members', [], $company)->assertForbidden();
            $this->api('GET', '/members/'.$this->member->id, [], $company)->assertForbidden();
        }

        User::factory()->admin()->create(['email' => 'staff@x.test', 'password' => Hash::make('Staff-Pass-123')]);
        $this->guest('POST', '/auth/login', ['email' => 'staff@x.test', 'password' => 'Staff-Pass-123'])->assertStatus(422);
    }
}
