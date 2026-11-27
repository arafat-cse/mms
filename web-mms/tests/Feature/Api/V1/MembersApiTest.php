<?php

namespace Tests\Feature\Api\V1;

use App\Models\Device;
use App\Models\Member;

class MembersApiTest extends ApiTestCase
{
    public function test_list_shows_only_my_family_with_the_box(): void
    {
        $response = $this->api('GET', '/members')->assertOk();

        $this->assertCount(1, $response->json());
        $response->assertJsonPath('0.name', 'Rahim')
            ->assertJsonPath('0.box.serial', 'SMMS-0001')
            ->assertJsonPath('0.box.status', 'online')
            ->assertJsonStructure(['0' => [
                'id', 'name', 'relation', 'age', 'color', 'notes', 'type', 'diabetes_type', 'glucose_low', 'glucose_high',
                'box' => ['id', 'serial', 'name', 'slot_count', 'status', 'last_seen_at', 'temp_alarm', 'time_valid'],
            ]]);
    }

    public function test_form_options_list_free_boxes_of_the_family_only(): void
    {
        $free = Device::factory()->create(['family_id' => $this->family->id, 'serial' => 'SMMS-0002']);
        Device::factory()->create(['family_id' => $this->otherFamily->id, 'serial' => 'SMMS-0003']);

        $this->api('GET', '/members/form-options')
            ->assertOk()
            ->assertJsonPath('free_boxes.0.id', $free->id)
            ->assertJsonCount(1, 'free_boxes')
            ->assertJsonStructure(['colors', 'relations', 'diabetes_types']);

        $this->api('GET', '/members/form-options?member='.$this->member->id)->assertOk()->assertJsonCount(2, 'free_boxes');
        $this->api('GET', '/members/form-options?member='.$this->otherMember->id)->assertForbidden();
    }

    public function test_a_relative_adds_a_diabetic_member_and_gives_a_free_box(): void
    {
        $free = Device::factory()->create(['family_id' => $this->family->id]);

        $response = $this->api('POST', '/members', [
            'name' => 'Amina', 'relation' => 'mother', 'age' => 70, 'color' => '#E11D48',
            'type' => 'diabetic', 'diabetes_type' => 'type2', 'glucose_low' => 80, 'glucose_high' => 200,
            'device_id' => $free->id, 'family_id' => $this->otherFamily->id,
        ], $this->relative);

        $response->assertCreated()
            ->assertJsonPath('type', 'diabetic')
            ->assertJsonPath('color', '#e11d48')
            ->assertJsonPath('glucose_high', 200)
            ->assertJsonPath('box.id', $free->id);

        $this->assertSame($this->family->id, Member::query()->findOrFail($response->json('id'))->family_id);
    }

    public function test_validation_errors_use_the_api_field_names(): void
    {
        $this->api('POST', '/members', ['name' => '', 'color' => '#006699', 'type' => 'diabetic'])
            ->assertStatus(422)
            ->assertJsonPath('errors.name.0', 'Please type the name.')
            ->assertJsonPath('errors.diabetes_type.0', 'Please choose the type of diabetes.');

        $this->api('POST', '/members', ['name' => 'X', 'color' => '#006699', 'type' => 'robot'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['type']);
    }

    public function test_another_familys_member_or_box_is_refused(): void
    {
        $this->api('GET', '/members/'.$this->otherMember->id)->assertForbidden();
        $this->api('PUT', '/members/'.$this->otherMember->id, ['name' => 'X', 'color' => '#006699'])->assertForbidden();
        $this->api('DELETE', '/members/'.$this->otherMember->id)->assertForbidden();

        $box = Device::factory()->create(['family_id' => $this->otherFamily->id]);
        $this->api('POST', '/members', ['name' => 'X', 'color' => '#006699', 'device_id' => $box->id])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['device_id']);
    }

    public function test_update_keeps_the_box_and_only_the_owner_may_take_it_away(): void
    {
        $this->api('PUT', '/members/'.$this->member->id, [
            'name' => 'Rahim Uddin', 'color' => '#006699', 'type' => 'general', 'device_id' => $this->device->id,
        ], $this->relative)->assertOk()->assertJsonPath('name', 'Rahim Uddin')->assertJsonPath('box.id', $this->device->id);

        $this->api('PUT', '/members/'.$this->member->id, [
            'name' => 'Rahim', 'color' => '#006699', 'device_id' => null,
        ], $this->relative)->assertForbidden();
        $this->assertSame($this->member->id, $this->device->fresh()->member_id);
        $this->assertSame('Rahim Uddin', $this->member->fresh()->name, 'the refused save is rolled back');

        $this->api('PUT', '/members/'.$this->member->id, ['name' => 'Rahim', 'color' => '#006699', 'device_id' => null])
            ->assertOk()
            ->assertJsonPath('box', null);
    }

    public function test_only_the_owner_removes_a_member(): void
    {
        $this->api('DELETE', '/members/'.$this->member->id, [], $this->relative)->assertForbidden();

        $this->api('DELETE', '/members/'.$this->member->id)->assertNoContent();
        $this->assertNull(Member::query()->find($this->member->id));
        $this->assertNull($this->device->fresh()->member_id);
    }
}
