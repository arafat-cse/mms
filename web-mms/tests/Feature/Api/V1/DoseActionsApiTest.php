<?php

namespace Tests\Feature\Api\V1;

use App\Models\Device;
use App\Models\DoseLog;
use App\Models\Medicine;
use App\Models\Member;
use App\Models\PushToken;
use App\Models\Schedule;
use App\Models\User;
use App\Services\DoseSweeper;
use App\Services\Push\PushMessage;
use App\Services\Push\PushSender;

/**
 * "Taken" / "Missed" from the phone, the box hearing about it, and the push reminders:
 * the box and the phone control the same doses.
 */
class DoseActionsApiTest extends ApiTestCase
{
    private const DEVICE_TOKEN = 'DOSE_ACTIONS_DEVICE_TOKEN_0123456789';

    /**
     * @var array<int, array{user_id: int, locale: string, message: PushMessage}>
     */
    private array $sent = [];

    protected function setUp(): void
    {
        parent::setUp();

        $this->device->forceFill(['token_hash' => Device::hashToken(self::DEVICE_TOKEN)])->save();

        $test = $this;
        $this->app->instance(PushSender::class, new class ($test) implements PushSender {
            public function __construct(private readonly DoseActionsApiTest $test)
            {
            }

            public function send(PushToken $token, PushMessage $message): bool
            {
                $this->test->record($token, $message);

                return true;
            }
        });
    }

    public function record(PushToken $token, PushMessage $message): void
    {
        $this->sent[] = ['user_id' => $token->user_id, 'locale' => $token->locale, 'message' => $message];
    }

    private function dose(string $scheduledFor = '2026-11-25 20:00:00', string $status = DoseLog::STATUS_PENDING, ?Member $member = null, string $name = 'Napa'): DoseLog
    {
        $member ??= $this->member;
        $medicine = Medicine::factory()->create(['member_id' => $member->id, 'name' => $name, 'strength' => '500 mg', 'slot' => 1]);
        $schedule = Schedule::factory()->create(['medicine_id' => $medicine->id]);

        return DoseLog::factory()->create([
            'schedule_id' => $schedule->id,
            'scheduled_for' => $scheduledFor,
            'status' => $status,
        ]);
    }

    private function register(User $user, string $locale = 'en'): void
    {
        $this->api('POST', '/push-tokens', ['token' => 'phone-'.$user->id, 'platform' => 'android', 'locale' => $locale], $user)
            ->assertNoContent();
    }

    /**
     * @param  array<string, mixed>  $body
     */
    private function boxSync(array $body = []): \Illuminate\Testing\TestResponse
    {
        $this->app['auth']->forgetGuards();

        return $this->postJson('/api/device/sync', $body + ['fw' => '1.0.0', 'schedule_version' => 0, 'events' => []], [
            'X-Device-Token' => self::DEVICE_TOKEN,
        ]);
    }

    // ---- the phone closes a dose ----------------------------------------------------------------

    public function test_taken_marks_the_dose_and_says_it_was_done_from_the_phone(): void
    {
        $dose = $this->dose();

        $this->api('POST', "/doses/{$dose->id}/confirm")
            ->assertOk()
            ->assertJsonPath('id', $dose->id)
            ->assertJsonPath('status.key', 'confirmed')
            ->assertJsonPath('status.label', 'Taken')
            ->assertJsonPath('confirmed_local_time', '02:30');

        $dose->refresh();
        $this->assertSame(DoseLog::STATUS_CONFIRMED, $dose->status);
        $this->assertSame(DoseLog::VIA_APP, $dose->resolved_via);
        $this->assertNotNull($dose->confirmed_at);
    }

    public function test_missed_marks_the_dose(): void
    {
        $dose = $this->dose();

        $this->api('POST', "/doses/{$dose->id}/miss")
            ->assertOk()
            ->assertJsonPath('status.key', 'missed')
            ->assertJsonPath('status.label', 'Missed');

        $this->assertSame(DoseLog::VIA_APP, $dose->refresh()->resolved_via);
    }

    public function test_pressing_twice_changes_nothing_and_a_snoozed_dose_can_be_closed(): void
    {
        $dose = $this->dose(status: DoseLog::STATUS_SNOOZED);

        $this->api('POST', "/doses/{$dose->id}/confirm")->assertOk();
        $first = $dose->refresh()->confirmed_at;

        $this->travel(5)->minutes();
        $this->api('POST', "/doses/{$dose->id}/confirm")->assertOk();

        $this->assertEquals($first, $dose->refresh()->confirmed_at);
    }

    public function test_a_missed_dose_can_be_taken_late_but_a_taken_dose_cannot_become_missed(): void
    {
        $missed = $this->dose(status: DoseLog::STATUS_MISSED);
        $this->api('POST', "/doses/{$missed->id}/confirm")->assertOk()->assertJsonPath('status.key', 'confirmed');

        $this->api('POST', "/doses/{$missed->id}/miss")
            ->assertStatus(422)
            ->assertJsonValidationErrors(['dose']);
        $this->assertSame(DoseLog::STATUS_CONFIRMED, $missed->refresh()->status);
    }

    public function test_a_dose_that_is_far_in_the_future_cannot_be_closed_yet(): void
    {
        // 3 hours from "now" (limit is 60 minutes).
        $future = $this->dose('2026-11-25 23:30:00');
        $soon = $this->dose('2026-11-25 21:00:00', name: 'Soon');

        $this->api('POST', "/doses/{$future->id}/confirm")->assertStatus(422)->assertJsonValidationErrors(['dose']);
        $this->api('POST', "/doses/{$future->id}/miss")->assertStatus(422);
        $this->api('POST', "/doses/{$soon->id}/confirm")->assertOk();
    }

    public function test_only_the_own_family_and_for_a_member_login_only_its_own_member(): void
    {
        $dose = $this->dose();
        $strangerDose = $this->dose(member: $this->otherMember, name: 'Stranger pill');
        $sister = Member::factory()->create(['family_id' => $this->family->id]);
        $sisterDose = $this->dose(member: $sister, name: 'Sister pill');
        $memberLogin = User::factory()->memberLogin($this->member)->create();

        $this->api('POST', "/doses/{$strangerDose->id}/confirm")->assertForbidden();
        $this->api('POST', "/doses/{$strangerDose->id}/miss")->assertForbidden();
        $this->assertSame(DoseLog::STATUS_PENDING, $strangerDose->refresh()->status);

        $this->api('POST', "/doses/{$sisterDose->id}/confirm", [], $memberLogin)->assertForbidden();
        $this->api('POST', "/doses/{$dose->id}/confirm", [], $memberLogin)->assertOk();
        $this->api('POST', "/doses/{$sisterDose->id}/confirm", [], $this->relative)->assertOk();

        $this->guest('POST', "/doses/{$dose->id}/confirm")->assertUnauthorized();
        $this->api('POST', '/doses/999999/confirm')->assertNotFound();
    }

    public function test_the_company_cannot_close_doses(): void
    {
        $dose = $this->dose();
        $admin = User::factory()->superAdmin()->create();

        $this->api('POST', "/doses/{$dose->id}/confirm", [], $admin)->assertForbidden();
    }

    // ---- the box hears about it -------------------------------------------------------------------

    public function test_the_box_is_told_about_doses_closed_on_the_phone(): void
    {
        $taken = $this->dose();
        $missed = $this->dose(name: 'Other');
        $this->dose(name: 'Untouched');
        $this->api('POST', "/doses/{$taken->id}/confirm")->assertOk();
        $this->api('POST', "/doses/{$missed->id}/miss")->assertOk();

        $resolved = $this->boxSync()->assertOk()->json('resolved');

        $this->assertCount(2, $resolved);
        $this->assertEqualsCanonicalizing([
            ['schedule_id' => $taken->schedule_id, 'scheduled_for' => $taken->scheduled_for->timestamp, 'status' => 'confirmed'],
            ['schedule_id' => $missed->schedule_id, 'scheduled_for' => $missed->scheduled_for->timestamp, 'status' => 'missed'],
        ], $resolved);
    }

    public function test_doses_closed_by_the_box_or_long_ago_are_not_sent_back(): void
    {
        $byBox = $this->dose(name: 'Box did it');
        $byBox->update(['status' => DoseLog::STATUS_CONFIRMED, 'resolved_via' => DoseLog::VIA_BOX, 'resolved_at' => now()]);
        $old = $this->dose(name: 'Old');
        $this->api('POST', "/doses/{$old->id}/confirm")->assertOk();
        $this->travel(13)->hours();

        $this->assertSame([], $this->boxSync()->assertOk()->json('resolved'));
    }

    public function test_a_box_without_a_member_gets_an_empty_list(): void
    {
        $this->device->update(['member_id' => null]);

        $this->assertSame([], $this->boxSync()->assertOk()->json('resolved'));
    }

    public function test_the_box_event_is_recorded_as_done_on_the_box_and_does_not_undo_the_phone(): void
    {
        $dose = $this->dose();

        $this->boxSync(['events' => [[
            'uid' => 'AA-1', 'schedule_id' => $dose->schedule_id, 'type' => 'confirmed',
            'scheduled_for' => $dose->scheduled_for->timestamp, 'occurred_at' => now()->timestamp,
        ]]])->assertOk();
        $dose->refresh();
        $this->assertSame(DoseLog::VIA_BOX, $dose->resolved_via);
        $this->assertSame(DoseLog::STATUS_CONFIRMED, $dose->status);

        // The phone had it first: a later "missed" from the box changes nothing.
        $phoneDose = $this->dose(name: 'Phone first');
        $this->api('POST', "/doses/{$phoneDose->id}/confirm")->assertOk();
        $this->boxSync(['events' => [[
            'uid' => 'AA-2', 'schedule_id' => $phoneDose->schedule_id, 'type' => 'missed',
            'scheduled_for' => $phoneDose->scheduled_for->timestamp, 'occurred_at' => now()->timestamp,
        ]]])->assertOk();
        $phoneDose->refresh();
        $this->assertSame(DoseLog::STATUS_CONFIRMED, $phoneDose->status);
        $this->assertSame(DoseLog::VIA_APP, $phoneDose->resolved_via);
    }

    public function test_the_sweep_records_that_the_server_closed_the_dose(): void
    {
        $dose = $this->dose('2026-11-25 18:00:00');

        $this->assertSame(1, app(DoseSweeper::class)->sweep());

        $dose->refresh();
        $this->assertSame(DoseLog::STATUS_MISSED, $dose->status);
        $this->assertSame(DoseLog::VIA_SERVER, $dose->resolved_via);
        $this->assertNotNull($dose->resolved_at);
    }

    // ---- "time for medicine" push ----------------------------------------------------------------------

    public function test_a_due_dose_is_pushed_once_as_data_only_in_each_phones_language(): void
    {
        $this->register($this->owner, 'bn');
        $this->register($this->relative, 'en');
        $dose = $this->dose('2026-11-25 20:25:00');

        $this->artisan('smartmms:push-alerts')->assertSuccessful();

        $this->assertCount(2, $this->sent);
        $en = collect($this->sent)->firstWhere('locale', 'en')['message'];
        $bn = collect($this->sent)->firstWhere('locale', 'bn')['message'];
        $this->assertTrue($en->dataOnly);
        $this->assertSame('Rahim: time for medicine', $en->title);
        $this->assertSame('Napa 500 mg – 1 tablet (compartment 1) at 02:25', $en->body);
        $this->assertSame('Rahim: ওষুধ খাওয়ার সময়', $bn->title);
        $this->assertSame('০২:২৫-এর Napa 500 mg – ১ tablet (খোপ ১)', $bn->body);
        $this->assertSame([
            'type' => 'due',
            'member_id' => (string) $this->member->id,
            'dose_ids' => (string) $dose->id,
            'route' => '/home',
        ], $en->data);

        $fcm = $en->toFcm('phone');
        $this->assertArrayNotHasKey('notification', $fcm);
        $this->assertSame('high', $fcm['android']['priority']);
        $this->assertSame('Rahim: time for medicine', $fcm['data']['title']);
        $this->assertSame((string) $dose->id, $fcm['data']['dose_ids']);

        $this->assertNotNull($dose->refresh()->due_pushed_at);

        $this->sent = [];
        $this->artisan('smartmms:push-alerts')->assertSuccessful();
        $this->assertSame([], $this->sent);
    }

    public function test_doses_due_together_are_one_push_with_all_ids(): void
    {
        $this->register($this->owner);
        $a = $this->dose('2026-11-25 20:25:00', name: 'Napa');
        $b = $this->dose('2026-11-25 20:25:00', name: 'Vitamin D');

        $this->artisan('smartmms:push-alerts')->assertSuccessful();

        $this->assertCount(1, $this->sent);
        $message = $this->sent[0]['message'];
        $this->assertSame("• Napa 500 mg – 1 tablet (compartment 1)\n• Vitamin D 500 mg – 1 tablet (compartment 1)", $message->body);
        $this->assertSame("{$a->id},{$b->id}", $message->data['dose_ids']);
    }

    public function test_no_reminder_for_future_old_closed_or_switched_off_doses(): void
    {
        $this->register($this->owner);
        $this->dose('2026-11-25 20:45:00', name: 'Later');
        $this->dose('2026-11-25 19:00:00', name: 'Too old');
        $this->dose('2026-11-25 20:25:00', DoseLog::STATUS_CONFIRMED, name: 'Box took it');
        $this->dose('2026-11-25 20:25:00', DoseLog::STATUS_SNOOZED, name: 'Box snoozed it');
        $off = $this->dose('2026-11-25 20:25:00', name: 'Switched off');
        $off->schedule->update(['enabled' => false]);
        $inactive = $this->dose('2026-11-25 20:25:00', name: 'Inactive');
        $inactive->schedule->medicine->update(['active' => false]);

        $this->artisan('smartmms:push-alerts')->assertSuccessful();

        $this->assertSame([], $this->sent);
    }

    public function test_a_member_login_only_gets_reminders_for_its_own_member_and_an_inactive_family_none(): void
    {
        $sister = Member::factory()->create(['family_id' => $this->family->id]);
        $sisterLogin = User::factory()->memberLogin($sister)->create();
        $rahimLogin = User::factory()->memberLogin($this->member)->create();
        $this->register($sisterLogin);
        $this->register($rahimLogin);
        $this->dose('2026-11-25 20:25:00');

        $this->artisan('smartmms:push-alerts')->assertSuccessful();
        $this->assertSame([$rahimLogin->id], array_column($this->sent, 'user_id'));

        $this->sent = [];
        $this->family->update(['active' => false]);
        $this->dose('2026-11-25 20:26:00', name: 'Second');
        $this->artisan('smartmms:push-alerts')->assertSuccessful();
        $this->assertSame([], $this->sent);
    }

    public function test_when_the_box_or_another_phone_closes_the_dose_every_phone_is_told_to_clear_it(): void
    {
        $this->register($this->owner);
        $dose = $this->dose('2026-11-25 20:25:00');
        $this->artisan('smartmms:push-alerts')->assertSuccessful();
        $this->sent = [];

        // Nothing closed yet: nothing to clear.
        $this->artisan('smartmms:push-alerts')->assertSuccessful();
        $this->assertSame([], $this->sent);

        $this->api('POST', "/doses/{$dose->id}/confirm", [], $this->relative)->assertOk();
        $this->artisan('smartmms:push-alerts')->assertSuccessful();

        $this->assertCount(1, $this->sent);
        $message = $this->sent[0]['message'];
        $this->assertTrue($message->dataOnly);
        $this->assertSame('resolved', $message->data['type']);
        $this->assertSame((string) $dose->id, $message->data['dose_ids']);

        // Only once.
        $this->sent = [];
        $this->artisan('smartmms:push-alerts')->assertSuccessful();
        $this->assertSame([], $this->sent);
    }

    public function test_no_clear_push_for_a_dose_that_was_never_announced(): void
    {
        $this->register($this->owner);
        $dose = $this->dose('2026-11-25 18:00:00');
        $this->api('POST', "/doses/{$dose->id}/confirm")->assertOk();

        $this->artisan('smartmms:push-alerts')->assertSuccessful();

        $this->assertSame([], $this->sent);
    }

    public function test_the_board_shows_the_new_doses_state_to_the_phone(): void
    {
        $dose = $this->dose('2026-11-25 20:25:00');

        $before = $this->api('GET', '/board')->assertOk()->json('members.0.doses.0');
        $this->assertSame('due', $before['status']['key']);

        $this->api('POST', "/doses/{$dose->id}/confirm")->assertOk();

        $after = $this->api('GET', '/board')->json('members.0.doses.0');
        $this->assertSame('confirmed', $after['status']['key']);
        $this->assertSame($dose->id, $after['id']);
    }
}
