<?php

namespace Tests\Feature\Api\V1;

use App\Models\DoseLog;
use App\Models\Medicine;
use App\Models\Schedule;
use App\Support\Bangla;

/**
 * Phase 15: "Accept-Language: bn" gives Bangla texts; codes and data stay the same; English unchanged.
 */
class BanglaApiTest extends ApiTestCase
{
    private function bangla(): static
    {
        return $this->withHeader('Accept-Language', 'bn-BD,bn;q=0.9,en;q=0.8');
    }

    private function missedDoseToday(): DoseLog
    {
        $medicine = Medicine::factory()->create(['member_id' => $this->member->id, 'name' => 'Napa', 'strength' => '500 mg', 'slot' => 1]);
        $schedule = Schedule::factory()->at('02:00')->create(['medicine_id' => $medicine->id]);

        // 2026-11-25 20:00 UTC = Thursday 26 Nov 02:00 in Dhaka (today in the tests).
        return DoseLog::factory()->create([
            'schedule_id' => $schedule->id,
            'scheduled_for' => '2026-11-25 20:00:00',
            'status' => DoseLog::STATUS_MISSED,
        ]);
    }

    public function test_board_texts_are_bangla_but_codes_and_times_stay(): void
    {
        $this->missedDoseToday();

        $this->bangla()->api('GET', '/board')
            ->assertOk()
            ->assertJsonPath('today_text', 'বৃহস্পতিবার, ২৬ নভেম্বর')
            ->assertJsonPath('alerts.0.message', 'Rahim আজ ১টি ডোজ খাননি।')
            ->assertJsonPath('alerts.0.type', 'missed')
            ->assertJsonPath('members.0.doses.0.status.key', 'missed')
            ->assertJsonPath('members.0.doses.0.status.label', 'খাওয়া হয়নি')
            ->assertJsonPath('members.0.doses.0.status.tone', 'red')
            ->assertJsonPath('members.0.doses.0.slot_label', 'সকাল')
            ->assertJsonPath('members.0.doses.0.local_time', '02:00')
            ->assertJsonPath('members.0.doses.0.medicine.name', 'Napa');
    }

    public function test_english_stays_exactly_as_before(): void
    {
        $this->missedDoseToday();

        $this->api('GET', '/board')
            ->assertOk()
            ->assertJsonPath('today_text', 'Thursday, 26 November')
            ->assertJsonPath('alerts.0.message', 'Rahim missed 1 dose today.')
            ->assertJsonPath('members.0.doses.0.status.label', 'Missed');

        // Any other language is English too.
        $this->withHeader('Accept-Language', 'fr')->api('GET', '/board')
            ->assertJsonPath('today_text', 'Thursday, 26 November');
    }

    public function test_the_locale_is_only_for_that_request(): void
    {
        $this->bangla()->api('GET', '/board')->assertOk();

        $this->assertSame('en', app()->getLocale());
        $this->app['auth']->forgetGuards();
        $this->withHeaders(['Accept-Language' => 'en'])->get('/login')->assertOk()->assertSee('Log in');
    }

    public function test_validation_errors_are_bangla_with_the_same_field_names(): void
    {
        $response = $this->bangla()->api('POST', '/medicines', ['member_id' => $this->member->id, 'kind' => 'oral'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['name', 'times', 'days', 'dose_text']);

        $this->assertSame('ওষুধের নাম লিখুন।', $response->json('errors.name.0'));
        $this->assertSame('অন্তত একটি সময় যোগ করুন।', $response->json('errors.times.0'));
        $this->assertStringContainsString('(আরও ', $response->json('message'));
        $this->assertDoesNotMatchRegularExpression('/[0-9]/', $response->json('message'));
    }

    public function test_laravel_default_rule_messages_are_bangla_too(): void
    {
        $response = $this->bangla()->api('PUT', '/me', ['name' => str_repeat('a', 300)])->assertStatus(422);

        $message = $response->json('errors.name.0');
        $this->assertMatchesRegularExpression('/\p{Bengali}/u', $message);
        $this->assertStringContainsString('নাম', $message);
        $this->assertDoesNotMatchRegularExpression('/[0-9]/', $message);
    }

    public function test_login_and_auth_errors_are_bangla(): void
    {
        $this->withHeader('Accept-Language', 'bn')
            ->postJson('/api/v1/auth/login', ['email' => 'owner@x.test', 'password' => 'wrong', 'device_name' => 'phone'])
            ->assertStatus(422)
            ->assertJsonPath('errors.email.0', 'ইমেইল বা পাসওয়ার্ড ভুল।');

        $this->withHeader('Accept-Language', 'bn')->getJson('/api/v1/me')
            ->assertStatus(401)
            ->assertJsonPath('message', 'আবার লগ ইন করুন।');

        $this->bangla()->api('GET', '/members/999999')
            ->assertStatus(404)
            ->assertJsonPath('message', 'খুঁজে পাওয়া যায়নি। হয়তো মুছে ফেলা হয়েছে।');

        $this->bangla()->api('GET', '/members/'.$this->otherMember->id)
            ->assertStatus(403)
            ->assertJsonPath('message', 'এটি করার অনুমতি আপনার নেই।');
    }

    public function test_wizard_summary_is_bangla(): void
    {
        $this->bangla()->api('POST', '/medicines', [
            'member_id' => $this->member->id,
            'name' => 'Metformin',
            'strength' => '500 mg',
            'kind' => 'oral',
            'slot' => 1,
            'times' => ['20:00', '08:00'],
            'days' => [1, 3],
            'dose_text' => '1 tablet',
            'meal' => 'after_meal',
        ])
            ->assertCreated()
            ->assertJsonPath('summary', 'Rahim-এর বক্স ০৮:০০ ও ২০:০০ (সোম, বুধ)-এ বাজবে এবং ১ নম্বর খোপের বাতি জ্বলবে।')
            ->assertJsonPath('medicine.name', 'Metformin')
            ->assertJsonPath('medicine.strength', '500 mg')
            ->assertJsonPath('medicine.schedules.0.days_label', 'সোম, বুধ')
            ->assertJsonPath('medicine.schedules.0.days', [1, 3])
            ->assertJsonPath('medicine.schedules.0.meal', 'after_meal');
    }

    public function test_boxes_timezones_and_bangla_compartment_names_saved_as_defaults(): void
    {
        $this->device->update(['last_rssi' => -70]);

        $this->bangla()->api('GET', '/boxes/'.$this->device->id)
            ->assertOk()
            ->assertJsonPath('signal', 'ভালো')
            ->assertJsonPath('slot_labels', ['সকাল', 'দুপুর', 'সন্ধ্যা', 'রাত'])
            ->assertJsonPath('status', 'online');

        $this->bangla()->api('GET', '/meta/timezones')
            ->assertOk()
            ->assertJsonFragment(['offset_min' => 360, 'label' => 'UTC+০৬:০০ · বাংলাদেশ (ঢাকা)']);

        // The app sends the Bangla default names back unchanged: they stay the English defaults.
        $this->bangla()->api('PUT', '/boxes/'.$this->device->id, [
            'tz_offset_min' => 360,
            'snooze_minutes' => 10,
            'missed_after_minutes' => 45,
            'sync_interval_sec' => 120,
            'buzzer_enabled' => true,
            'temp_monitor' => true,
            'temp_min' => 2,
            'temp_max' => 8,
            'slot_labels' => ['সকাল', 'দুপুর', 'ওষুধের খোপ', 'রাত'],
        ])->assertOk()->assertJsonPath('slot_labels', ['সকাল', 'দুপুর', 'ওষুধের খোপ', 'রাত']);

        $this->assertSame([1 => 'Morning', 2 => 'Noon', 3 => 'ওষুধের খোপ', 4 => 'Night'], $this->device->fresh()->slotLabels());
    }

    public function test_csv_header_is_bangla_and_rows_unchanged(): void
    {
        $this->missedDoseToday();

        $csv = $this->bangla()->api('GET', '/history/export')->assertOk()->getContent();

        $this->assertStringStartsWith("\xEF\xBB\xBF".'তারিখ,সময়,সদস্য,ওষুধ', $csv);
        $this->assertStringContainsString('Napa', $csv);
        $this->assertStringContainsString('2026-11-26', $csv);
    }

    public function test_diabetes_glucose_and_login_texts_are_bangla(): void
    {
        $this->member->update(['type' => 'diabetic', 'diabetes_type' => 'type2']);

        $this->bangla()->api('GET', '/diabetes/'.$this->member->id)
            ->assertOk()
            ->assertJsonPath('today_text', 'বৃহস্পতিবার, ২৬ নভেম্বর')
            ->assertJsonPath('disclaimer', 'SmartMMS শুধু মনে করিয়ে দেওয়া আর হিসাব রাখার একটি টুল। এটি ইনসুলিনের ডোজ হিসাব করে না বা পরামর্শ দেয় না, এবং এটি কোনো চিকিৎসা যন্ত্র নয়। ডাক্তারের প্রেসক্রিপশন মেনে চলুন।')
            ->assertJsonPath('storage.temperature.state', 'no_reading_yet')
            ->assertJsonPath('storage.temperature.label', 'এখনও মাপা হয়নি');

        $this->bangla()->api('POST', '/diabetes/'.$this->member->id.'/glucose', [
            'value_mgdl' => 480,
            'context' => 'random',
            'measured_at' => '2026-11-26 02:00',
        ])
            ->assertCreated()
            ->assertJsonPath('reading.level.key', 'high')
            ->assertJsonPath('reading.level.label', 'বেশি')
            ->assertJsonPath('safety_note', 'এই সংখ্যাটি স্বাভাবিক সীমার অনেক বাইরে। মানুষটি অসুস্থ বোধ করলে তাঁর ডাক্তার বা জরুরি নম্বরে ফোন করুন।');

        $login = $this->bangla()->api('POST', '/logins', ['name' => 'Rina', 'email' => 'rina@x.test'])->assertCreated();
        $this->assertStringStartsWith('আসসালামু আলাইকুম Rina,', $login->json('message'));
        $this->assertStringContainsString($login->json('temporary_password'), $login->json('message'));
    }

    public function test_dynamic_sentences(): void
    {
        $this->assertSame(
            'Karim-এর বক্স অফলাইন (শেষ দেখা গেছে ৩ মিনিট আগে)। রিমাইন্ডার বক্সে না-ও পৌঁছাতে পারে।',
            Bangla::text("Karim's box is offline (last seen 3 minutes ago). Reminders may not reach it.")
        );
        $this->assertSame(
            'Karim-এর বক্স: সংরক্ষণের তাপমাত্রা সতর্কতা (১২.৫ °C)। ওষুধটি দেখে নিন।',
            Bangla::text("Karim's box: storage temperature alarm (12.5 °C). Check the medicine.")
        );
        $this->assertSame('খোপ ৩', Bangla::text('Compartment 3'));
        $this->assertSame('ওষুধের নাম লিখুন। (আরও ২টি ভুল)', Bangla::text('Please type the name of the medicine. (and 2 more errors)'));
        $this->assertSame('Unknown English stays', Bangla::text('Unknown English stays'));

        $login = Bangla::text("Hello Rina,\nHere is your login for the Rahman Family SmartMMS account.\n\n"
            ."Website: http://x.test/login\nEmail: rina@x.test\nTemporary password: Ab3dEf7h\n\n"
            .'You will be asked to choose your own password when you log in.');
        $this->assertStringContainsString('অস্থায়ী পাসওয়ার্ড: Ab3dEf7h', $login);
        $this->assertStringContainsString('ইমেইল: rina@x.test', $login);
        $this->assertStringContainsString('ওয়েবসাইট: http://x.test/login', $login);
    }
}
