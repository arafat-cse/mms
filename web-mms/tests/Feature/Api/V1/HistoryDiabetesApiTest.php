<?php

namespace Tests\Feature\Api\V1;

use App\Models\DoseLog;
use App\Models\GlucoseReading;
use App\Models\Medicine;
use App\Models\Member;
use App\Models\Schedule;
use Carbon\Carbon;

class HistoryDiabetesApiTest extends ApiTestCase
{
    private function pastDose(string $utc, string $status): DoseLog
    {
        $medicine = Medicine::factory()->create(['member_id' => $this->member->id, 'name' => 'Napa', 'slot' => 1]);
        $schedule = Schedule::factory()->create(['medicine_id' => $medicine->id]);

        return DoseLog::factory()->create([
            'schedule_id' => $schedule->id,
            'scheduled_for' => Carbon::parse($utc, 'UTC'),
            'status' => $status,
            'confirmed_at' => $status === 'confirmed' ? Carbon::parse($utc, 'UTC')->addMinutes(3) : null,
        ]);
    }

    // ---- history ---------------------------------------------------------------------------

    public function test_history_lists_past_doses_with_summary_and_filters(): void
    {
        $this->pastDose('2026-11-24 02:00:00', 'confirmed');
        $this->pastDose('2026-11-25 02:00:00', 'missed');
        $this->pastDose('2026-11-27 02:00:00', 'pending'); // upcoming: not history

        $response = $this->api('GET', '/history')->assertOk();

        $response->assertJsonPath('summary.taken', 1)
            ->assertJsonPath('summary.missed', 1)
            ->assertJsonPath('summary.on_time_percent', 50)
            ->assertJsonPath('summary.total', 2)
            ->assertJsonPath('meta.total', 2)
            ->assertJsonPath('data.0.status.key', 'missed')
            ->assertJsonPath('data.1.status.label', 'Taken')
            ->assertJsonPath('data.1.confirmed_local_time', '08:03')
            ->assertJsonPath('filters.from', '2026-11-20')
            ->assertJsonPath('filters.to', '2026-11-26');

        $this->api('GET', '/history?status=missed')->assertJsonPath('meta.total', 1);
        $this->api('GET', '/history?member='.$this->otherMember->id)
            ->assertStatus(422)
            ->assertJsonPath('errors.member.0', 'Please choose one of your family members.');
        $this->api('GET', '/history?from=2026-11-10&to=2026-11-01')->assertStatus(422)->assertJsonValidationErrors(['to']);
    }

    public function test_history_csv_is_the_website_download(): void
    {
        $this->pastDose('2026-11-24 02:00:00', 'confirmed');

        $response = $this->api('GET', '/history/export');

        $response->assertOk()->assertHeader('content-type', 'text/csv; charset=UTF-8');
        $csv = $response->streamedContent();
        $this->assertStringContainsString('Date,Time,Member,Medicine', $csv);
        $this->assertStringContainsString('Napa', $csv);
    }

    // ---- diabetes --------------------------------------------------------------------------

    public function test_diabetes_list_overview_and_insulin_page(): void
    {
        $this->member->update(['type' => 'diabetic', 'diabetes_type' => 'type2']);
        $insulin = Medicine::factory()->insulin('long')->create(['member_id' => $this->member->id, 'slot' => 4, 'name' => 'Lantus']);
        Schedule::factory()->insulin(20)->at('22:00')->create(['medicine_id' => $insulin->id]);
        GlucoseReading::factory()->create(['member_id' => $this->member->id, 'value_mgdl' => 60, 'measured_at' => now()->subHour()]);

        $this->api('GET', '/diabetes')
            ->assertOk()
            ->assertJsonCount(1)
            ->assertJsonPath('0.latest.value_mgdl', 60)
            ->assertJsonPath('0.latest.level.key', 'low');

        $this->api('GET', '/diabetes/'.$this->member->id)
            ->assertOk()
            ->assertJsonPath('stats.count', 1)
            ->assertJsonPath('stats.low_count', 1)
            ->assertJsonPath('storage.temperature.state', 'no_reading_yet')
            ->assertJsonStructure(['member', 'latest', 'stats', 'doses' => ['insulin', 'other'], 'storage', 'disclaimer']);

        $this->api('GET', '/diabetes/'.$this->member->id.'/insulin')
            ->assertOk()
            ->assertJsonCount(1)
            ->assertJsonPath('0.name', 'Lantus')
            ->assertJsonPath('0.schedules.0.insulin_units', 20);
    }

    public function test_a_general_member_is_404_and_another_family_403(): void
    {
        $this->api('GET', '/diabetes/'.$this->member->id)->assertNotFound();
        $this->api('GET', '/diabetes/'.$this->member->id.'/glucose')->assertNotFound();

        $this->otherMember->update(['type' => 'diabetic', 'diabetes_type' => 'type1']);
        $this->api('GET', '/diabetes/'.$this->otherMember->id)->assertForbidden();
        $this->api('POST', '/diabetes/'.$this->otherMember->id.'/glucose', [
            'value_mgdl' => 100, 'context' => 'fasting', 'measured_at' => '2026-11-26 02:00',
        ])->assertForbidden();
    }

    public function test_glucose_add_list_change_and_delete(): void
    {
        $this->member->update(['type' => 'diabetic', 'diabetes_type' => 'type2']);

        $created = $this->api('POST', '/diabetes/'.$this->member->id.'/glucose', [
            'value_mgdl' => 450, 'context' => 'fasting', 'measured_at' => '2026-11-26 02:15', 'note' => 'after tea',
        ], $this->relative);

        $created->assertCreated()
            ->assertJsonPath('reading.local_time', '02:15')
            ->assertJsonPath('reading.measured_at', '2026-11-25T20:15:00Z')
            ->assertJsonPath('reading.level.key', 'high')
            ->assertJsonPath('reading.entered_by', $this->relative->name)
            ->assertJsonPath('safety_note', 'This number is far outside the usual range. If the person feels unwell, call their doctor or the emergency number.');
        $id = $created->json('reading.id');

        $this->api('GET', '/diabetes/'.$this->member->id.'/glucose?days=14')
            ->assertOk()
            ->assertJsonPath('days', 14)
            ->assertJsonPath('chart.0.local', '2026-11-26T02:15')
            ->assertJsonPath('target.low', 70)
            ->assertJsonPath('data.0.id', $id)
            ->assertJsonStructure(['stats', 'chart', 'target', 'data', 'meta']);

        $this->api('PUT', '/glucose/'.$id, ['value_mgdl' => 120, 'context' => 'after_meal', 'measured_at' => '2026-11-26 02:20'])
            ->assertOk()
            ->assertJsonPath('reading.level.key', 'in_range')
            ->assertJsonPath('safety_note', null);

        $this->api('POST', '/diabetes/'.$this->member->id.'/glucose', [
            'value_mgdl' => 5, 'context' => 'teatime', 'measured_at' => '2026-11-27 10:00',
        ])->assertStatus(422)->assertJsonValidationErrors(['value_mgdl', 'context', 'measured_at']);

        $this->api('DELETE', '/glucose/'.$id)->assertNoContent();
        $this->assertNull(GlucoseReading::query()->find($id));
    }

    public function test_another_familys_reading_is_refused(): void
    {
        $other = Member::factory()->diabetic()->create(['family_id' => $this->otherFamily->id]);
        $reading = GlucoseReading::factory()->create(['member_id' => $other->id]);

        $this->api('PUT', '/glucose/'.$reading->id, ['value_mgdl' => 100, 'context' => 'fasting', 'measured_at' => '2026-11-26 02:00'])->assertForbidden();
        $this->api('DELETE', '/glucose/'.$reading->id)->assertForbidden();
        $this->assertNotNull($reading->fresh());
    }

    public function test_glucose_csv_is_the_website_download(): void
    {
        $this->member->update(['type' => 'diabetic', 'diabetes_type' => 'type2']);
        GlucoseReading::factory()->create(['member_id' => $this->member->id, 'value_mgdl' => 111]);

        $response = $this->api('GET', '/diabetes/'.$this->member->id.'/glucose/export?days=7');

        $response->assertOk();
        $this->assertStringContainsString('111', $response->streamedContent());
    }
}
