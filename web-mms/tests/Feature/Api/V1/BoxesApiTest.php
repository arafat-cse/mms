<?php

namespace Tests\Feature\Api\V1;

use App\Models\Device;
use App\Models\Member;

class BoxesApiTest extends ApiTestCase
{
    /**
     * @return array<string, mixed>
     */
    private function settings(array $overrides = []): array
    {
        return $overrides + [
            'tz_offset_min' => 360,
            'snooze_minutes' => 10,
            'missed_after_minutes' => 45,
            'sync_interval_sec' => 120,
            'buzzer_enabled' => false,
            'temp_monitor' => true,
            'temp_min' => 2,
            'temp_max' => 8,
            'slot_labels' => ['Sokal', '', 'Bikal', 'Rat'],
        ];
    }

    public function test_list_shows_my_boxes_with_status_settings_and_no_token(): void
    {
        Device::factory()->create(['family_id' => $this->otherFamily->id]);
        $this->device->update(['last_rssi' => -70, 'fw_version' => '1.0.0', 'last_temp_c' => 5.0]);

        $response = $this->api('GET', '/boxes')->assertOk()->assertJsonCount(1);

        $response->assertJsonPath('0.serial', 'SMMS-0001')
            ->assertJsonPath('0.member.name', 'Rahim')
            ->assertJsonPath('0.signal', 'Good')
            ->assertJsonPath('0.temperature.state', 'in_range')
            ->assertJsonPath('0.slot_labels', ['Morning', 'Noon', 'Evening', 'Night'])
            ->assertJsonPath('0.can_unassign', true)
            ->assertJsonStructure(['0' => ['settings' => [
                'tz_offset_min', 'snooze_minutes', 'missed_after_minutes', 'sync_interval_sec',
                'buzzer_enabled', 'temp_monitor', 'temp_min', 'temp_max',
            ], 'test_pending', 'give_to', 'firmware', 'rssi']]);

        $this->assertStringNotContainsString('token', strtolower((string) $response->getContent()));

        $this->api('GET', '/boxes', [], $this->relative)->assertJsonPath('0.can_unassign', false);
    }

    public function test_settings_save_with_the_website_rules_and_bump_the_version(): void
    {
        $version = $this->device->schedule_version;

        $this->api('PUT', '/boxes/'.$this->device->id, $this->settings(), $this->relative)
            ->assertOk()
            ->assertJsonPath('settings.snooze_minutes', 10)
            ->assertJsonPath('settings.buzzer_enabled', false)
            ->assertJsonPath('slot_labels', ['Sokal', 'Noon', 'Bikal', 'Rat']);

        $this->assertGreaterThan($version, $this->device->fresh()->schedule_version);

        $this->api('PUT', '/boxes/'.$this->device->id, $this->settings(['missed_after_minutes' => 5, 'temp_max' => 1]))
            ->assertStatus(422)
            ->assertJsonPath('errors.missed_after_minutes.0', 'The "missed after" time must be longer than the snooze time.')
            ->assertJsonValidationErrors(['temp_max']);
    }

    public function test_timezones_list(): void
    {
        $this->api('GET', '/meta/timezones')
            ->assertOk()
            ->assertJsonFragment(['offset_min' => 360, 'label' => 'UTC+06:00 · Bangladesh (Dhaka)']);
    }

    public function test_give_take_away_and_test_a_box(): void
    {
        $this->api('PATCH', '/boxes/'.$this->device->id.'/unassign', [], $this->relative)->assertForbidden();
        $this->api('PATCH', '/boxes/'.$this->device->id.'/unassign')->assertOk()->assertJsonPath('member', null);

        $nobody = Member::factory()->create(['family_id' => $this->family->id, 'name' => 'Karim']);

        $this->api('GET', '/boxes/'.$this->device->id)->assertOk()->assertJsonCount(2, 'give_to');

        $this->api('PATCH', '/boxes/'.$this->device->id.'/assign', ['member_id' => $nobody->id], $this->relative)
            ->assertOk()
            ->assertJsonPath('member.name', 'Karim');

        $other = Device::factory()->create(['family_id' => $this->family->id]);
        $this->api('PATCH', '/boxes/'.$other->id.'/assign', ['member_id' => $nobody->id])
            ->assertStatus(422)
            ->assertJsonPath('errors.member_id.0', 'Karim already has a box.');
        $this->api('PATCH', '/boxes/'.$other->id.'/assign', ['member_id' => $this->otherMember->id])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['member_id']);

        $this->api('POST', '/boxes/'.$this->device->id.'/test')->assertOk()->assertJsonPath('test_pending', true);
        $this->assertSame('test', $this->device->fresh()->pending_command);
    }

    public function test_another_familys_box_is_refused(): void
    {
        $box = Device::factory()->create(['family_id' => $this->otherFamily->id]);

        $this->api('GET', '/boxes/'.$box->id)->assertForbidden();
        $this->api('PUT', '/boxes/'.$box->id, $this->settings())->assertForbidden();
        $this->api('POST', '/boxes/'.$box->id.'/test')->assertForbidden();
        $this->api('PATCH', '/boxes/'.$box->id.'/assign', ['member_id' => $this->member->id])->assertForbidden();
        $this->assertNull($box->fresh()->pending_command);
    }
}
