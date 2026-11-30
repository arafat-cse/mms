<?php

namespace Tests\Feature\Api\V1;

use App\Models\Device;
use App\Models\DoseLog;
use App\Models\Medicine;
use App\Models\PushToken;
use App\Models\Schedule;
use App\Models\User;
use App\Services\Push\FcmPushSender;
use App\Services\Push\PushMessage;
use App\Services\Push\PushSender;
use Illuminate\Http\Client\Request as HttpRequest;
use Illuminate\Support\Facades\Http;

/**
 * Phase 16: phones register for push alerts; the scheduler pushes missed doses, temperature alarms
 * and offline boxes once, in each phone's language.
 */
class PushTest extends ApiTestCase
{
    /**
     * @var array<int, array{user_id: int, locale: string, message: PushMessage}>
     */
    private array $sent = [];

    protected function setUp(): void
    {
        parent::setUp();

        $test = $this;
        $this->app->instance(PushSender::class, new class ($test) implements PushSender {
            public function __construct(private readonly PushTest $test)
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

    private function register(User $user, string $token, string $locale): void
    {
        $this->api('POST', '/push-tokens', ['token' => $token, 'platform' => 'android', 'locale' => $locale], $user)
            ->assertNoContent();
    }

    private function runAlerts(): void
    {
        $this->artisan('smartmms:push-alerts')->assertSuccessful();
    }

    private function missed(string $scheduledFor, ?int $slot = 1, string $name = 'Napa'): DoseLog
    {
        $medicine = Medicine::factory()->create(['member_id' => $this->member->id, 'name' => $name, 'strength' => '500 mg', 'slot' => $slot]);
        $schedule = Schedule::factory()->create(['medicine_id' => $medicine->id]);

        return DoseLog::factory()->create([
            'schedule_id' => $schedule->id,
            'scheduled_for' => $scheduledFor,
            'status' => DoseLog::STATUS_MISSED,
        ]);
    }

    /**
     * @return array<int, PushMessage>
     */
    private function messagesFor(string $locale): array
    {
        return array_values(array_map(
            fn (array $s) => $s['message'],
            array_filter($this->sent, fn (array $s) => $s['locale'] === $locale),
        ));
    }

    // ---- registering a phone ---------------------------------------------------------------

    public function test_register_update_and_remove_a_phone(): void
    {
        $this->register($this->owner, 'fcm-token-A', 'en');
        $this->register($this->owner, 'fcm-token-A', 'bn');

        $this->assertSame(1, PushToken::query()->count());
        $this->assertSame('bn', PushToken::query()->first()->locale);

        $this->api('POST', '/push-tokens', ['token' => 'x', 'platform' => 'ios', 'locale' => 'fr'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['platform', 'locale']);

        $this->api('DELETE', '/push-tokens', ['token' => 'fcm-token-A'])->assertNoContent();
        $this->assertSame(0, PushToken::query()->count());
    }

    public function test_logout_and_password_change_remove_the_phone(): void
    {
        $this->register($this->relative, 'relative-phone', 'en');
        $this->api('POST', '/auth/logout', [], $this->relative)->assertNoContent();
        $this->assertSame(0, PushToken::query()->count());

        // Owner on two phones; changing the password in the app keeps this phone, ends the other one.
        $this->register($this->owner, 'owner-phone-1', 'en');
        $second = \App\Support\ApiToken::issue($this->owner, 'second phone');
        $this->app['auth']->forgetGuards();
        $this->postJson('/api/v1/push-tokens', ['token' => 'owner-phone-2', 'platform' => 'android', 'locale' => 'bn'], [
            'Authorization' => 'Bearer '.$second,
        ])->assertNoContent();
        $this->assertSame(2, PushToken::query()->count());

        $this->api('PUT', '/me/password', [
            'current_password' => 'password',
            'password' => 'new-password-123',
            'password_confirmation' => 'new-password-123',
        ])->assertNoContent();

        $this->assertSame(['owner-phone-1'], PushToken::query()->pluck('token')->all());
    }

    public function test_not_allowed_while_a_temporary_password_is_used(): void
    {
        $this->relative->update(['must_change_password' => true]);

        $this->api('POST', '/push-tokens', ['token' => 't', 'platform' => 'android', 'locale' => 'en'], $this->relative)
            ->assertForbidden()
            ->assertJsonPath('code', 'must_change_password');
    }

    // ---- missed doses -------------------------------------------------------------------------

    public function test_one_missed_dose_is_pushed_once_in_each_phones_language(): void
    {
        $this->register($this->owner, 'owner-phone', 'bn');
        $this->register($this->relative, 'relative-phone', 'en');
        $dose = $this->missed('2026-11-25 20:00:00');

        $this->runAlerts();

        $this->assertCount(2, $this->sent);
        $en = $this->messagesFor('en')[0];
        $bn = $this->messagesFor('bn')[0];
        $this->assertSame('Missed dose', $en->title);
        $this->assertSame('Rahim did not take Napa 500 mg at 02:00 (compartment 1).', $en->body);
        $this->assertSame('ওষুধ খাওয়া হয়নি', $bn->title);
        $this->assertSame('Rahim ০২:০০-এর Napa 500 mg খাননি (খোপ ১)।', $bn->body);
        $this->assertSame([
            'type' => 'missed',
            'member_id' => (string) $this->member->id,
            'route' => '/home',
            'dose_id' => (string) $dose->id,
            'device_id' => (string) $this->device->id,
        ], $en->data);

        $fcm = $en->toFcm('owner-phone');
        $this->assertSame('smartmms_alerts', $fcm['android']['notification']['channel_id']);
        $this->assertSame('high', $fcm['android']['priority']);

        // Next minute: nothing new.
        $this->sent = [];
        $this->runAlerts();
        $this->assertSame([], $this->sent);
    }

    public function test_a_member_login_only_gets_alerts_about_its_own_member(): void
    {
        $sister = \App\Models\Member::factory()->create(['family_id' => $this->family->id]);
        $sisterLogin = User::factory()->memberLogin($sister)->create();
        $rahimLogin = User::factory()->memberLogin($this->member)->create();
        $this->register($this->owner, 'owner-phone', 'en');
        $this->register($sisterLogin, 'sister-phone', 'en');
        $this->register($rahimLogin, 'rahim-phone', 'en');
        $this->missed('2026-11-25 20:00:00');

        $this->runAlerts();

        $this->assertEqualsCanonicalizing([$this->owner->id, $rahimLogin->id], array_column($this->sent, 'user_id'));
    }

    public function test_several_missed_doses_of_a_member_are_one_alert(): void
    {
        $this->register($this->owner, 'owner-phone', 'bn');
        $this->missed('2026-11-25 20:00:00', 1, 'Napa');
        $this->missed('2026-11-25 20:00:00', null, 'Vitamin D');

        $this->runAlerts();

        $this->assertCount(1, $this->sent);
        $message = $this->sent[0]['message'];
        $this->assertSame('Rahim ২টি ডোজ খাননি: Napa 500 mg (০২:০০), Vitamin D 500 mg (০২:০০)।', $message->body);
        $this->assertArrayNotHasKey('dose_id', $message->data);
    }

    public function test_a_box_reporting_days_old_doses_late_sends_no_alert(): void
    {
        $this->register($this->owner, 'owner-phone', 'en');

        // Became "missed" just now (box came back online), but the dose was due three days ago.
        $this->missed('2026-11-22 20:00:00');
        $this->runAlerts();

        $this->assertSame([], $this->sent);
    }

    public function test_old_missed_doses_and_switched_off_families_are_never_pushed(): void
    {
        $this->register($this->owner, 'owner-phone', 'en');

        $old = $this->missed('2026-11-25 10:00:00');
        $old->forceFill(['updated_at' => now()->subHours(7)])->saveQuietly();

        $this->runAlerts();
        $this->assertSame([], $this->sent);

        $this->family->update(['active' => false]);
        $this->missed('2026-11-25 20:00:00');
        $this->runAlerts();
        $this->assertSame([], $this->sent);

        // Switched on again later: the old alert does not come as a surprise.
        $this->family->update(['active' => true]);
        $this->runAlerts();
        $this->assertSame([], $this->sent);
    }

    public function test_only_valid_logins_get_alerts(): void
    {
        $this->register($this->owner, 'owner-phone', 'en');
        $this->register($this->relative, 'relative-phone', 'en');

        // Relative's password was reset on the website: their phone login is no longer valid.
        $this->relative->forceFill(['password' => 'something-else-1'])->save();
        $this->otherOwner->forceFill(['active' => true])->save();
        $this->register($this->otherOwner, 'stranger-phone', 'en');

        $this->missed('2026-11-25 20:00:00');
        $this->runAlerts();

        $this->assertSame([$this->owner->id], array_column($this->sent, 'user_id'));
    }

    // ---- temperature and offline episodes -----------------------------------------------------

    public function test_temperature_alarm_once_per_alarm(): void
    {
        $this->register($this->owner, 'owner-phone', 'en');
        $this->device->update(['temp_alarm' => true, 'last_temp_c' => 12.5, 'temp_min' => 2, 'temp_max' => 8]);

        $this->runAlerts();
        $this->assertCount(1, $this->sent);
        $message = $this->sent[0]['message'];
        $this->assertSame('Storage temperature alarm', $message->title);
        $this->assertSame("Rahim's box: 12.5 °C, safe range 2–8 °C.", $message->body);
        $this->assertSame('/boxes', $message->data['route']);
        $this->assertSame('temperature', $message->data['type']);

        $this->sent = [];
        $this->runAlerts();
        $this->assertSame([], $this->sent);

        $this->device->update(['temp_alarm' => false]);
        $this->runAlerts();
        $this->device->update(['temp_alarm' => true]);
        $this->runAlerts();
        $this->assertCount(1, $this->sent);
    }

    public function test_temperature_alarm_in_bangla(): void
    {
        $this->register($this->owner, 'owner-phone', 'bn');
        $this->device->update(['temp_alarm' => true, 'last_temp_c' => 12.5, 'temp_min' => 2, 'temp_max' => 8]);

        $this->runAlerts();

        $this->assertSame('তাপমাত্রা সতর্কতা', $this->sent[0]['message']->title);
        $this->assertSame('Rahim-এর বক্স: ১২.৫ °C, নিরাপদ সীমা ২–৮ °C।', $this->sent[0]['message']->body);
    }

    public function test_offline_box_once_per_offline_spell(): void
    {
        $this->register($this->owner, 'owner-phone', 'en');
        $this->register($this->relative, 'relative-phone', 'bn');
        $this->device->update(['last_seen_at' => now()->subMinutes(130)]);
        // A box that never connected is not "offline" for alerts.
        Device::factory()->create(['family_id' => $this->family->id, 'member_id' => null, 'last_seen_at' => null]);

        $this->runAlerts();
        $this->assertCount(2, $this->sent);
        $this->assertSame("Rahim's box has not connected for 2 hours. Reminders may not reach it.", $this->messagesFor('en')[0]->body);
        $this->assertSame('Rahim-এর বক্স ২ ঘণ্টা ধরে সংযুক্ত হয়নি। রিমাইন্ডার বক্সে না-ও পৌঁছাতে পারে।', $this->messagesFor('bn')[0]->body);
        $this->assertSame('offline', $this->sent[0]['message']->data['type']);

        $this->sent = [];
        $this->runAlerts();
        $this->assertSame([], $this->sent);

        // The box comes back, then goes away again: a new alert.
        $this->travel(1)->minutes();
        $this->device->update(['last_seen_at' => now()]);
        $this->runAlerts();
        $this->travel(61)->minutes();
        $this->runAlerts();
        $this->assertCount(2, $this->sent);
        $this->assertSame("Rahim's box has not connected for 1 hour. Reminders may not reach it.", $this->messagesFor('en')[0]->body);
    }

    // ---- FCM driver ---------------------------------------------------------------------------

    private function fcmSender(): FcmPushSender
    {
        // A throwaway key made only for these tests (tests/Fixtures), never a real Firebase key.
        $pem = (string) file_get_contents(base_path('tests/Fixtures/fcm-test-key.pem'));
        $path = tempnam(sys_get_temp_dir(), 'fcm');
        file_put_contents($path, json_encode([
            'type' => 'service_account',
            'project_id' => 'smartmms-test',
            'client_email' => 'push@smartmms-test.iam.gserviceaccount.com',
            'private_key' => $pem,
            'token_uri' => 'https://oauth2.googleapis.com/token',
        ]));

        return new FcmPushSender($path);
    }

    public function test_fcm_driver_sends_with_a_cached_oauth_token(): void
    {
        Http::fake([
            'oauth2.googleapis.com/*' => Http::response(['access_token' => 'ya29.test', 'expires_in' => 3600]),
            'fcm.googleapis.com/*' => Http::response(['name' => 'projects/smartmms-test/messages/1']),
        ]);
        $this->register($this->owner, 'owner-phone', 'en');
        $token = PushToken::query()->firstOrFail();
        $sender = $this->fcmSender();
        $message = new PushMessage('Missed dose', 'Body', ['type' => 'missed', 'member_id' => '1', 'route' => '/home']);

        $this->assertTrue($sender->send($token, $message));
        $this->assertTrue($sender->send($token, $message));

        Http::assertSentCount(3); // one OAuth exchange + two messages
        Http::assertSent(fn (HttpRequest $request) => $request->url() === 'https://oauth2.googleapis.com/token'
            && $request['grant_type'] === 'urn:ietf:params:oauth:grant-type:jwt-bearer'
            && substr_count((string) $request['assertion'], '.') === 2);
        Http::assertSent(fn (HttpRequest $request) => $request->url() === 'https://fcm.googleapis.com/v1/projects/smartmms-test/messages:send'
            && $request->hasHeader('Authorization', 'Bearer ya29.test')
            && $request['message']['token'] === 'owner-phone'
            && $request['message']['data']['route'] === '/home'
            && $request['message']['android']['notification']['channel_id'] === 'smartmms_alerts');
        $this->assertNotNull($token->fresh()->last_used_at);
    }

    public function test_fcm_driver_removes_a_dead_phone_token(): void
    {
        Http::fake([
            'oauth2.googleapis.com/*' => Http::response(['access_token' => 'ya29.test']),
            'fcm.googleapis.com/*' => Http::response([
                'error' => [
                    'code' => 404,
                    'status' => 'NOT_FOUND',
                    'details' => [['@type' => 'type.googleapis.com/google.firebase.fcm.v1.FcmError', 'errorCode' => 'UNREGISTERED']],
                ],
            ], 404),
        ]);
        $this->register($this->owner, 'old-phone', 'en');

        $sent = $this->fcmSender()->send(PushToken::query()->firstOrFail(), new PushMessage('T', 'B', ['type' => 'missed']));

        $this->assertFalse($sent);
        $this->assertSame(0, PushToken::query()->count());
    }

    public function test_fcm_driver_without_a_key_file_does_not_crash(): void
    {
        Http::fake();
        $this->register($this->owner, 'phone', 'en');

        $sent = (new FcmPushSender('C:/does/not/exist.json'))->send(PushToken::query()->firstOrFail(), new PushMessage('T', 'B', []));

        $this->assertFalse($sent);
        $this->assertSame(1, PushToken::query()->count());
        Http::assertNothingSent();
    }

    public function test_driver_comes_from_config(): void
    {
        $this->app->forgetInstance(PushSender::class);
        unset($this->app[PushSender::class]);
        (new \App\Providers\PushServiceProvider($this->app))->register();

        config(['smartmms.push.driver' => 'fcm']);
        $this->assertInstanceOf(FcmPushSender::class, $this->app->make(PushSender::class));
        config(['smartmms.push.driver' => 'null']);
        $this->assertInstanceOf(\App\Services\Push\NullPushSender::class, $this->app->make(PushSender::class));
        config(['smartmms.push.driver' => 'log']);
        $this->assertInstanceOf(\App\Services\Push\LogPushSender::class, $this->app->make(PushSender::class));
    }
}
