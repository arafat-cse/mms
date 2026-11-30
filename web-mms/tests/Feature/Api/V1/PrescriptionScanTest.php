<?php

namespace Tests\Feature\Api\V1;

use App\Models\Medicine;
use App\Models\Member;
use App\Services\PrescriptionScan\ClaudePrescriptionReader;
use App\Services\PrescriptionScan\FakePrescriptionReader;
use App\Services\PrescriptionScan\PrescriptionReader;
use App\Services\PrescriptionScan\PrescriptionScanFailed;
use Illuminate\Http\UploadedFile;
use Illuminate\Testing\TestResponse;

/**
 * Phase 17: the app sends a prescription photo, the API returns the medicines for the review screen.
 */
class PrescriptionScanTest extends ApiTestCase
{
    private FakePrescriptionReader $reader;

    protected function setUp(): void
    {
        parent::setUp();

        $this->reader = new FakePrescriptionReader();
        $this->app->instance(PrescriptionReader::class, $this->reader);
    }

    private function scan(?Member $member = null, array $data = [], string $language = 'en'): TestResponse
    {
        $this->app['auth']->forgetGuards();
        $member ??= $this->member;
        $data += ['photo' => UploadedFile::fake()->image('prescription.jpg', 1200, 1600)];

        return $this->withHeaders([
            'Accept' => 'application/json',
            'Accept-Language' => $language,
            'Authorization' => 'Bearer '.$this->tokenFor($this->owner),
        ])->post("/api/v1/members/{$member->id}/prescription-scan", $data);
    }

    public function test_it_returns_the_medicines_and_the_compartment_for_each_time(): void
    {
        $response = $this->scan()->assertOk();

        $response->assertJsonPath('medicines.0.name', 'Napa')
            ->assertJsonPath('medicines.0.doses.0', ['time' => 'morning', 'amount' => '1', 'unit' => 'tablet'])
            ->assertJsonPath('medicines.0.doses.1.time', 'night')
            ->assertJsonPath('medicines.0.meal', 'after_meal')
            ->assertJsonPath('medicines.0.duration_days', 7)
            ->assertJsonPath('medicines.1.doses.0.amount', '½')
            ->assertJsonPath('medicines.1.ongoing', true)
            ->assertJsonPath('medicines.2.form', 'insulin')
            ->assertJsonPath('medicines.2.insulin_type', 'mixed')
            ->assertJsonPath('suggested_slots', ['morning' => 1, 'noon' => 2, 'evening' => 3, 'night' => 4])
            ->assertJsonStructure(['medicines' => [['name', 'strength', 'form', 'insulin_type', 'doses', 'meal', 'duration_days', 'ongoing', 'confidence', 'raw_text', 'note']], 'warnings']);

        $this->assertSame(1, $this->reader->calls);
        $this->assertStringContainsString('Check every medicine', $response->json('warnings.0'));
    }

    public function test_nothing_is_saved(): void
    {
        $before = Medicine::query()->count();

        $this->scan()->assertOk();

        $this->assertSame($before, Medicine::query()->count());
    }

    public function test_unknown_values_from_the_reader_are_cleaned_up(): void
    {
        $this->reader->result = [
            'is_prescription' => true,
            'readable' => false,
            'medicines' => [
                ['name' => '  ', 'doses' => []],
                [
                    'name' => 'Seclo', 'strength' => '20 mg', 'form' => 'spaceship', 'insulin_type' => 'x',
                    'doses' => [
                        ['time' => 'night', 'amount' => '1', 'unit' => 'capsule'],
                        ['time' => 'morning', 'amount' => '1', 'unit' => 'bucket'],
                        ['time' => 'morning', 'amount' => '2', 'unit' => 'capsule'],
                        ['time' => 'lunch', 'amount' => '1', 'unit' => 'capsule'],
                        ['time' => 'noon', 'amount' => '0', 'unit' => 'capsule'],
                    ],
                    'meal' => 'sometimes', 'duration_days' => 9999, 'ongoing' => false, 'confidence' => 'low',
                    'raw_text' => 'Cap. Seclo 20 1+0+1', 'note' => 'unclear',
                ],
            ],
        ];

        $response = $this->scan()->assertOk();

        $response->assertJsonCount(1, 'medicines')
            ->assertJsonPath('medicines.0.form', 'other')
            ->assertJsonPath('medicines.0.insulin_type', 'not_insulin')
            ->assertJsonPath('medicines.0.meal', 'any')
            ->assertJsonPath('medicines.0.duration_days', 365)
            // morning first (first value kept, unknown unit -> other), night; "lunch" and amount 0 dropped
            ->assertJsonPath('medicines.0.doses', [
                ['time' => 'morning', 'amount' => '1', 'unit' => 'other'],
                ['time' => 'night', 'amount' => '1', 'unit' => 'capsule'],
            ]);
        $this->assertCount(3, $response->json('warnings'), 'general + hard to read + low confidence');
    }

    public function test_compartments_follow_the_names_the_family_gave_them(): void
    {
        $this->device->update(['slot_count' => 3, 'slot_labels' => ['সকাল', 'দুপুর', 'রাত']]);

        $this->scan()->assertOk()->assertJsonPath('suggested_slots', ['morning' => 1, 'noon' => 2, 'evening' => 3, 'night' => 3]);

        $boxless = Member::factory()->create(['family_id' => $this->family->id]);
        $this->scan($boxless)->assertOk()->assertJsonPath('suggested_slots', []);
    }

    public function test_compartments_by_position_when_names_do_not_say_the_time(): void
    {
        $this->device->update(['slot_count' => 2, 'slot_labels' => ['Blue', 'Green']]);

        $this->scan()->assertOk()->assertJsonPath('suggested_slots', ['morning' => 1, 'noon' => 1, 'evening' => 2, 'night' => 2]);
    }

    public function test_not_configured_tells_the_app_to_let_people_type(): void
    {
        $this->reader->isConfigured = false;

        $this->scan()->assertStatus(503)
            ->assertJsonPath('code', 'scan_not_configured')
            ->assertJsonPath('suggested_slots.morning', 1);
        $this->assertSame(0, $this->reader->calls);
    }

    public function test_a_failed_read_gives_a_friendly_message(): void
    {
        $this->app->instance(PrescriptionReader::class, new class () implements PrescriptionReader {
            public function configured(): bool
            {
                return true;
            }

            public function read(string $imageBytes, string $mediaType): array
            {
                throw new PrescriptionScanFailed('Claude is busy: 529', busy: true);
            }
        });

        $this->scan()->assertStatus(502)
            ->assertJsonPath('code', 'scan_failed')
            ->assertJsonPath('message', 'Reading the prescription is busy right now. Please try again in a minute, or type the medicines.');
    }

    public function test_a_photo_that_is_not_a_prescription(): void
    {
        $this->reader->result = ['is_prescription' => false, 'readable' => true, 'medicines' => []];

        $this->scan()->assertStatus(422)->assertJsonPath('code', 'not_a_prescription');
    }

    public function test_bangla_messages(): void
    {
        $this->reader->isConfigured = false;

        $this->scan(language: 'bn')->assertStatus(503)
            ->assertJsonPath('message', 'প্রেসক্রিপশন পড়া এখনো চালু হয়নি। ছবি দেখে দেখে ওষুধগুলো লিখে নিতে পারেন।');
    }

    public function test_only_a_photo_is_accepted(): void
    {
        $this->scan(data: ['photo' => UploadedFile::fake()->create('notes.pdf', 100, 'application/pdf')])
            ->assertStatus(422)->assertJsonValidationErrors('photo');

        $this->scan(data: ['photo' => UploadedFile::fake()->image('huge.jpg')->size(20000)])
            ->assertStatus(422)->assertJsonValidationErrors('photo');

        $this->assertSame(0, $this->reader->calls);
    }

    public function test_another_familys_member_is_refused_before_reading(): void
    {
        $this->scan($this->otherMember)->assertForbidden();

        $this->assertSame(0, $this->reader->calls);
    }

    public function test_the_scan_limit_is_separate_from_the_general_api_limit(): void
    {
        config(['smartmms.prescription_scan.per_hour' => 2]);

        // Plenty of ordinary requests first: they must not use up the scans.
        for ($i = 0; $i < 25; $i++) {
            $this->api('GET', '/me')->assertOk();
        }

        $this->scan()->assertOk();
        $this->scan()->assertOk();
        $this->scan()->assertStatus(429);
        $this->api('GET', '/me')->assertOk();
    }

    public function test_the_claude_request_sends_the_image_and_a_strict_schema(): void
    {
        $reader = new ClaudePrescriptionReader('sk-test', 'claude-opus-5-5', 'high');
        $request = $reader->request('PNGDATA', 'image/png');

        $this->assertSame('claude-opus-5-5', $request['model']);
        $this->assertSame('default', $request['fallbacks']);
        $this->assertSame(['server-side-fallback-2026-07-01'], $request['betas']);
        $image = $request['messages'][0]['content'][0];
        $this->assertSame(['type' => 'base64', 'mediaType' => 'image/png', 'data' => base64_encode('PNGDATA')], $image['source']);
        $this->assertSame('json_schema', $request['outputConfig']['format']['type']);
        $this->assertStringContainsString('১+০+১', $request['system'][0]['text']);

        // Structured outputs: every object closed and every property required.
        $check = function (array $schema) use (&$check): void {
            if (($schema['type'] ?? null) === 'object') {
                $this->assertFalse($schema['additionalProperties']);
                $this->assertEqualsCanonicalizing(array_keys($schema['properties']), $schema['required']);
                foreach ($schema['properties'] as $property) {
                    $check($property);
                }
            }
            if (($schema['type'] ?? null) === 'array') {
                $check($schema['items']);
            }
        };
        $check(ClaudePrescriptionReader::schema());

        $this->assertFalse((new ClaudePrescriptionReader(null, 'claude-opus-5-5'))->configured());
        $this->expectException(PrescriptionScanFailed::class);
        (new ClaudePrescriptionReader('', 'claude-opus-5-5'))->read('x', 'image/png');
    }
}
