<?php

namespace Tests\Feature\Api\V1;

use App\Models\DoseLog;
use App\Models\Medicine;
use App\Models\Member;
use App\Models\Schedule;
use App\Models\User;

/**
 * GET /api/v1/doses/upcoming: the open doses of the next hours, for the phone's own reminders and widget.
 * Test clock: 2026-11-25 20:30 UTC.
 */
class UpcomingDosesApiTest extends ApiTestCase
{
    private function dose(string $scheduledFor, string $status = DoseLog::STATUS_PENDING, ?Member $member = null, string $name = 'Napa', array $schedule = [], array $medicine = []): DoseLog
    {
        $member ??= $this->member;
        $medicine = Medicine::factory()->create($medicine + ['member_id' => $member->id, 'name' => $name, 'strength' => '500 mg', 'slot' => 1]);
        $schedule = Schedule::factory()->create($schedule + ['medicine_id' => $medicine->id]);

        return DoseLog::factory()->create([
            'schedule_id' => $schedule->id,
            'scheduled_for' => $scheduledFor,
            'status' => $status,
        ]);
    }

    public function test_it_returns_the_open_doses_in_time_order_with_the_dose_shape(): void
    {
        $later = $this->dose('2026-11-26 14:00:00', name: 'Late');      // tomorrow
        $soon = $this->dose('2026-11-25 21:00:00', name: 'Soon');       // in 30 minutes
        $snoozed = $this->dose('2026-11-25 20:00:00', DoseLog::STATUS_SNOOZED, name: 'Snoozed'); // 30 minutes ago

        $response = $this->api('GET', '/doses/upcoming')->assertOk();

        $response->assertJsonPath('now', '2026-11-25T20:30:00Z');
        $this->assertSame([$snoozed->id, $soon->id, $later->id], collect($response->json('doses'))->pluck('id')->all());
        $response->assertJsonStructure(['now', 'doses' => [[
            'id', 'schedule_id', 'member' => ['id', 'name', 'color'], 'medicine' => ['id', 'name', 'strength', 'kind'],
            'slot', 'slot_label', 'dose_text', 'insulin_units', 'meal', 'scheduled_for', 'local_date', 'local_time',
            'status' => ['key', 'label', 'tone'],
        ]]]);
        $response->assertJsonPath('doses.1.scheduled_for', '2026-11-25T21:00:00Z')
            ->assertJsonPath('doses.1.local_time', '03:00')       // Dhaka
            ->assertJsonPath('doses.1.local_date', '2026-11-26')
            ->assertJsonPath('doses.1.status.key', 'pending')
            ->assertJsonPath('doses.0.status.key', 'snoozed');
    }

    public function test_it_includes_tomorrows_doses_and_leaves_out_what_is_too_far_or_too_old(): void
    {
        $tomorrow = $this->dose('2026-11-26 20:00:00');                 // +23.5 h
        $this->dose('2026-11-27 20:31:00', name: 'Far');                 // beyond 48 h
        $this->dose('2026-11-25 17:00:00', name: 'Old');                 // 3.5 h ago

        $ids = collect($this->api('GET', '/doses/upcoming')->assertOk()->json('doses'))->pluck('id')->all();

        $this->assertSame([$tomorrow->id], $ids);
    }

    public function test_only_open_doses_of_enabled_schedules_and_active_medicines(): void
    {
        $open = $this->dose('2026-11-25 21:00:00', name: 'Open');
        $this->dose('2026-11-25 21:00:00', DoseLog::STATUS_CONFIRMED, name: 'Taken');
        $this->dose('2026-11-25 21:00:00', DoseLog::STATUS_MISSED, name: 'Missed');
        $this->dose('2026-11-25 21:00:00', schedule: ['enabled' => false], name: 'TimeOff');
        $this->dose('2026-11-25 21:00:00', medicine: ['active' => false], name: 'MedicineOff');

        $ids = collect($this->api('GET', '/doses/upcoming')->assertOk()->json('doses'))->pluck('id')->all();

        $this->assertSame([$open->id], $ids);
    }

    public function test_hours_is_clamped(): void
    {
        $this->dose('2026-11-25 21:00:00', name: 'Inside1h');                 // +30 min
        $this->dose('2026-11-25 22:00:00', name: 'Outside1h');                // +1.5 h
        $threeDays = $this->dose('2026-11-28 20:00:00', name: 'ThreeDays');   // +71.5 h
        $this->dose('2026-11-28 21:00:00', name: 'TooFar');                   // +72.5 h

        $this->assertCount(1, $this->api('GET', '/doses/upcoming?hours=1')->json('doses'));
        $this->assertCount(1, $this->api('GET', '/doses/upcoming?hours=0')->json('doses'), 'minimum is 1 hour');

        $ids = collect($this->api('GET', '/doses/upcoming?hours=9999')->assertOk()->json('doses'))->pluck('id')->all();
        $this->assertContains($threeDays->id, $ids, 'the maximum is 72 hours');
        $this->assertCount(3, $ids);
    }

    public function test_other_families_are_never_included(): void
    {
        $this->dose('2026-11-25 21:00:00', member: $this->otherMember, name: 'Theirs');
        $mine = $this->dose('2026-11-25 21:00:00', name: 'Mine');

        $ids = collect($this->api('GET', '/doses/upcoming')->assertOk()->json('doses'))->pluck('id')->all();

        $this->assertSame([$mine->id], $ids);
    }

    public function test_a_switched_off_family_has_no_upcoming_doses(): void
    {
        $this->dose('2026-11-25 21:00:00');
        $this->family->update(['active' => false]);

        // An inactive family's logins are refused before this point.
        $this->api('GET', '/doses/upcoming')->assertStatus(401);
    }

    public function test_a_member_login_sees_only_its_own_member(): void
    {
        $brother = Member::factory()->create(['family_id' => $this->family->id, 'name' => 'Karim']);
        $mine = $this->dose('2026-11-25 21:00:00', name: 'Mine');
        $this->dose('2026-11-25 21:00:00', member: $brother, name: 'Brothers');

        $login = User::factory()->memberLogin($this->member)->create(['email' => 'rahim@x.test', 'must_change_password' => false]);

        $ids = collect($this->api('GET', '/doses/upcoming', [], $login)->assertOk()->json('doses'))->pluck('id')->all();
        $this->assertSame([$mine->id], $ids);

        // The owner sees both.
        $this->assertCount(2, $this->api('GET', '/doses/upcoming')->json('doses'));
    }

    public function test_company_logins_are_refused(): void
    {
        $this->dose('2026-11-25 21:00:00');
        $admin = User::factory()->superAdmin()->create(['email' => 'boss@x.test']);

        $this->guest('GET', '/doses/upcoming')->assertUnauthorized();
        $this->api('GET', '/doses/upcoming', [], $admin)->assertStatus(403);
    }

    public function test_texts_come_in_bangla(): void
    {
        $this->dose('2026-11-25 21:00:00');

        $this->app['auth']->forgetGuards();
        $response = $this->withHeaders([
            'Accept' => 'application/json',
            'Accept-Language' => 'bn',
            'Authorization' => 'Bearer '.$this->tokenFor($this->owner),
        ])->getJson('/api/v1/doses/upcoming')->assertOk();

        $this->assertMatchesRegularExpression('/[\x{0980}-\x{09FF}]/u', $response->json('doses.0.status.label'));
        $this->assertSame('pending', $response->json('doses.0.status.key'));
        $this->assertSame('03:00', $response->json('doses.0.local_time'), 'data stays ASCII');
    }
}
