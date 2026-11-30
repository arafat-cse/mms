<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Device;
use App\Models\Member;
use App\Services\PrescriptionScan\ClaudePrescriptionReader;
use App\Services\PrescriptionScan\PrescriptionReader;
use App\Services\PrescriptionScan\PrescriptionScanFailed;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

/**
 * POST /api/v1/members/{member}/prescription-scan
 *
 * Reads a prescription photo and returns the medicines it found, for the app's review screen.
 * Nothing is saved here: the family checks every line and adds the medicines with POST /medicines.
 * The photo stays in memory only (no file, no database row, no log line with the image or its text).
 */
class PrescriptionScanController extends Controller
{
    private const TIME_WORDS = [
        'morning' => ['morning', 'সকাল'],
        'noon' => ['noon', 'afternoon', 'lunch', 'দুপুর'],
        'evening' => ['evening', 'সন্ধ্যা', 'বিকাল'],
        'night' => ['night', 'bedtime', 'রাত'],
    ];

    public function __invoke(Request $request, Member $member, PrescriptionReader $reader): JsonResponse
    {
        $this->authorize('update', $member);

        $maxKb = (int) config('smartmms.prescription_scan.max_kb', 10240);
        $request->validate([
            'photo' => ['required', 'file', 'mimetypes:image/jpeg,image/png,image/webp', 'max:'.$maxKb],
        ], [
            'photo.required' => __('Please take or choose a photo of the prescription.'),
            'photo.mimetypes' => __('Please send a photo (JPEG, PNG or WebP).'),
            'photo.max' => __('The photo is too large. Please take it again.'),
            'photo.file' => __('Please take or choose a photo of the prescription.'),
        ]);

        $suggested = $this->suggestedSlots($member->device);

        if (! $reader->configured()) {
            return response()->json([
                'message' => __('Reading prescriptions is not switched on yet. You can type the medicines while looking at the photo.'),
                'code' => 'scan_not_configured',
                'suggested_slots' => $suggested,
            ], 503);
        }

        $photo = $request->file('photo');

        try {
            $result = $reader->read((string) file_get_contents($photo->getRealPath()), (string) $photo->getMimeType());
        } catch (PrescriptionScanFailed $e) {
            // Log the reason only: never the photo or what it says.
            Log::warning('Prescription scan failed', ['reason' => $e->getMessage(), 'user_id' => $request->user()->id]);

            return response()->json([
                'message' => $e->busy
                    ? __('Reading the prescription is busy right now. Please try again in a minute, or type the medicines.')
                    : __('The prescription could not be read. Please try a clearer photo, or type the medicines.'),
                'code' => 'scan_failed',
                'suggested_slots' => $suggested,
            ], 502);
        } finally {
            @unlink($photo->getRealPath());
        }

        if (! $result['is_prescription']) {
            return response()->json([
                'message' => __('This does not look like a prescription. Please take a photo of the whole prescription.'),
                'code' => 'not_a_prescription',
                'suggested_slots' => $suggested,
            ], 422);
        }

        $medicines = array_values(array_filter(array_map([$this, 'clean'], $result['medicines'])));

        $warnings = [__('Check every medicine against the prescription before adding. SmartMMS can misread handwriting.')];
        if (! $result['readable']) {
            $warnings[] = __('Parts of the photo were hard to read. Please check carefully or take a clearer photo.');
        }
        if (collect($medicines)->contains(fn (array $m) => $m['confidence'] === 'low')) {
            $warnings[] = __('Lines marked “check” were hard to read.');
        }

        return response()->json([
            'medicines' => $medicines,
            'suggested_slots' => $suggested,
            'warnings' => $warnings,
        ]);
    }

    /**
     * Keeps only known values, so the app never gets a time, unit or form it cannot show.
     *
     * @param  array<string, mixed>  $m
     * @return array<string, mixed>|null
     */
    private function clean(array $m): ?array
    {
        $name = trim((string) ($m['name'] ?? ''));
        if ($name === '') {
            return null;
        }

        $doses = [];
        foreach ((array) ($m['doses'] ?? []) as $dose) {
            $time = $dose['time'] ?? null;
            if (! in_array($time, ClaudePrescriptionReader::TIMES, true) || isset($doses[$time])) {
                continue;
            }
            $amount = trim(mb_substr((string) ($dose['amount'] ?? ''), 0, 10));
            if ($amount === '' || $amount === '0') {
                continue;
            }
            $unit = in_array($dose['unit'] ?? null, ClaudePrescriptionReader::UNITS, true) ? $dose['unit'] : 'other';
            $doses[$time] = ['time' => $time, 'amount' => $amount, 'unit' => $unit];
        }
        // Morning, noon, evening, night order.
        $doses = array_values(array_filter(array_map(fn ($t) => $doses[$t] ?? null, ClaudePrescriptionReader::TIMES)));

        $pick = fn (string $key, array $allowed, string $default) => in_array($m[$key] ?? null, $allowed, true) ? $m[$key] : $default;

        return [
            'name' => mb_substr($name, 0, 120),
            'strength' => mb_substr(trim((string) ($m['strength'] ?? '')), 0, 60),
            'form' => $pick('form', ClaudePrescriptionReader::FORMS, 'other'),
            'insulin_type' => $pick('insulin_type', ClaudePrescriptionReader::INSULIN_TYPES, 'not_insulin'),
            'doses' => $doses,
            'meal' => $pick('meal', ['any', 'before_meal', 'after_meal'], 'any'),
            'duration_days' => max(0, min(365, (int) ($m['duration_days'] ?? 0))),
            'ongoing' => (bool) ($m['ongoing'] ?? false),
            'confidence' => $pick('confidence', ['high', 'medium', 'low'], 'low'),
            'raw_text' => mb_substr(trim((string) ($m['raw_text'] ?? '')), 0, 300),
            'note' => mb_substr(trim((string) ($m['note'] ?? '')), 0, 300),
        ];
    }

    /**
     * Which compartment of the member's box fits each time of day: a compartment named for that time
     * (English or Bangla), else by position (first = morning, last = night). Empty without a box.
     *
     * @return array<string, int>
     */
    private function suggestedSlots(?Device $device): array
    {
        if ($device === null) {
            return [];
        }

        $labels = $device->slotLabels();
        $count = max(1, (int) $device->slot_count);
        $byPosition = [
            'morning' => 1,
            'noon' => $count >= 3 ? 2 : 1,
            'evening' => $count >= 4 ? 3 : $count,
            'night' => $count,
        ];

        $slots = [];
        foreach (self::TIME_WORDS as $time => $words) {
            foreach ($labels as $number => $label) {
                $label = mb_strtolower((string) $label);
                foreach ($words as $word) {
                    if ($label !== '' && str_contains($label, $word)) {
                        $slots[$time] = (int) $number;
                        continue 3;
                    }
                }
            }
            $slots[$time] = $byPosition[$time];
        }

        return $slots;
    }
}
