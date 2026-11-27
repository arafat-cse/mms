<?php

namespace Tests\Feature\Api\V1;

use App\Models\DoseLog;
use App\Models\Medicine;
use App\Models\Schedule;

class MedicinesApiTest extends ApiTestCase
{
    /**
     * @return array<string, mixed>
     */
    private function wizard(array $overrides = []): array
    {
        return $overrides + [
            'member_id' => $this->member->id,
            'name' => 'Metformin',
            'strength' => '500 mg',
            'kind' => 'oral',
            'slot' => 1,
            'times' => ['20:00', '08:00'],
            'days' => [0, 1, 2, 3, 4, 5, 6],
            'dose_text' => '1 tablet',
            'meal' => 'after_meal',
            'notes' => 'With water',
        ];
    }

    public function test_the_wizard_creates_the_medicine_its_times_and_todays_doses(): void
    {
        $response = $this->api('POST', '/medicines', $this->wizard(), $this->relative);

        $response->assertCreated()
            ->assertJsonPath('summary', "Rahim's box will beep at 08:00 and 20:00 and light compartment 1.")
            ->assertJsonPath('medicine.name', 'Metformin')
            ->assertJsonPath('medicine.notes', 'With water')
            ->assertJsonPath('medicine.slot_label', 'Morning')
            ->assertJsonPath('medicine.schedules.0.time', '08:00')
            ->assertJsonPath('medicine.schedules.0.meal', 'after_meal')
            ->assertJsonPath('medicine.schedules.0.days_label', 'Every day')
            ->assertJsonCount(2, 'medicine.schedules');

        $board = $this->api('GET', '/board')->assertOk();
        $board->assertJsonPath('members.0.total', 2)
            ->assertJsonPath('members.0.doses.0.local_time', '08:00')
            ->assertJsonPath('members.0.doses.0.local_date', '2026-11-26')
            ->assertJsonPath('members.0.doses.0.scheduled_for', '2026-11-26T02:00:00Z')
            ->assertJsonPath('members.0.doses.0.status.key', 'pending')
            ->assertJsonPath('members.0.doses.0.status.label', 'Waiting')
            ->assertJsonStructure(['today_text', 'alerts', 'members' => ['0' => ['member', 'doses', 'taken', 'total']]]);
    }

    public function test_insulin_needs_type_and_units_and_errors_use_api_names(): void
    {
        $this->api('POST', '/medicines', $this->wizard(['kind' => 'insulin', 'dose_text' => '', 'meal' => 'sometimes']))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['insulin_type', 'insulin_units', 'meal'])
            ->assertJsonMissingValidationErrors(['meal_relation']);

        $this->api('POST', '/medicines', $this->wizard(['slot' => 9]))
            ->assertStatus(422)
            ->assertJsonPath('errors.slot.0', 'This box has compartments 1 to 4.');

        $this->api('POST', '/medicines', $this->wizard(['member_id' => $this->otherMember->id]))
            ->assertStatus(422)
            ->assertJsonPath('errors.member_id.0', 'Please choose one of your family members.');
    }

    public function test_index_shows_medicines_and_the_week_and_compartments_show_contents(): void
    {
        $this->api('POST', '/medicines', $this->wizard())->assertCreated();

        $this->api('GET', '/medicines')
            ->assertOk()
            ->assertJsonPath('member.id', $this->member->id)
            ->assertJsonPath('medicines.0.name', 'Metformin')
            ->assertJsonPath('week.rows.0.time', '08:00')
            ->assertJsonPath('week.rows.0.days.3.0.name', 'Metformin')
            ->assertJsonCount(7, 'week.rows.0.days');

        $this->api('GET', '/members/'.$this->member->id.'/compartments')
            ->assertOk()
            ->assertJsonCount(4)
            ->assertJsonPath('0.label', 'Morning')
            ->assertJsonPath('0.contents.0', 'Metformin');

        $this->api('GET', '/medicines?member='.$this->otherMember->id)->assertForbidden();
        $this->api('GET', '/members/'.$this->otherMember->id.'/compartments')->assertForbidden();
    }

    public function test_edit_switch_off_and_delete_a_medicine(): void
    {
        $id = $this->api('POST', '/medicines', $this->wizard())->json('medicine.id');

        $this->api('GET', '/medicines/'.$id)->assertOk()->assertJsonPath('id', $id);

        $this->api('PUT', '/medicines/'.$id, ['name' => 'Metformin XR', 'slot' => 2, 'notes' => 'Night'])
            ->assertOk()
            ->assertJsonPath('name', 'Metformin XR')
            ->assertJsonPath('slot_label', 'Noon')
            ->assertJsonPath('notes', 'Night');

        $this->api('PATCH', '/medicines/'.$id.'/toggle')->assertOk()->assertJsonPath('active', false);
        $this->assertSame(0, DoseLog::query()->whereIn('status', ['pending', 'snoozed'])->count(), 'open doses removed');
        $this->api('PATCH', '/medicines/'.$id.'/toggle')->assertOk()->assertJsonPath('active', true);

        $this->api('DELETE', '/medicines/'.$id)->assertNoContent();
        $this->assertNull(Medicine::query()->find($id));
    }

    public function test_dose_times_add_change_switch_off_and_delete(): void
    {
        $id = $this->api('POST', '/medicines', $this->wizard(['times' => ['08:00']]))->json('medicine.id');

        $added = $this->api('POST', "/medicines/{$id}/times", [
            'times' => ['22:00'], 'days' => [1, 3], 'dose_text' => 'half tablet', 'meal' => 'before_meal',
        ])->assertCreated();
        $added->assertJsonCount(1)->assertJsonPath('0.time', '22:00')->assertJsonPath('0.days_label', 'Mon, Wed');
        $timeId = $added->json('0.id');

        $this->api('PUT', "/times/{$timeId}", [
            'time' => '21:30', 'days' => [0, 1, 2, 3, 4, 5, 6], 'dose_text' => '1 tablet', 'meal' => 'any',
        ])->assertOk()->assertJsonPath('time', '21:30')->assertJsonPath('meal', 'any');

        $this->api('PUT', "/times/{$timeId}", ['time' => '25:00', 'days' => [], 'dose_text' => 'x'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['time', 'days']);

        $this->api('PATCH', "/times/{$timeId}/toggle")->assertOk()->assertJsonPath('enabled', false);
        $this->api('DELETE', "/times/{$timeId}")->assertNoContent();
        $this->assertNull(Schedule::query()->find($timeId));
    }

    public function test_another_familys_medicine_and_times_are_refused(): void
    {
        $medicine = Medicine::factory()->create(['member_id' => $this->otherMember->id]);
        $schedule = Schedule::factory()->create(['medicine_id' => $medicine->id]);

        $this->api('GET', "/medicines/{$medicine->id}")->assertForbidden();
        $this->api('PUT', "/medicines/{$medicine->id}", ['name' => 'X'])->assertForbidden();
        $this->api('PATCH', "/medicines/{$medicine->id}/toggle")->assertForbidden();
        $this->api('DELETE', "/medicines/{$medicine->id}")->assertForbidden();
        $this->api('POST', "/medicines/{$medicine->id}/times", ['times' => ['09:00'], 'days' => [1], 'dose_text' => 'x'])->assertForbidden();
        $this->api('PUT', "/times/{$schedule->id}", ['time' => '09:00', 'days' => [1], 'dose_text' => 'x'])->assertForbidden();
        $this->api('DELETE', "/times/{$schedule->id}")->assertForbidden();

        $this->assertNotNull(Medicine::query()->find($medicine->id));
    }
}
