<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\BoxBriefResource;
use App\Http\Resources\V1\DoseResource;
use App\Http\Resources\V1\GlucoseReadingResource;
use App\Http\Resources\V1\MedicineResource;
use App\Http\Resources\V1\MemberResource;
use App\Models\Device;
use App\Models\GlucoseReading;
use App\Models\Medicine;
use App\Models\Member;
use App\Services\GlucoseStats;
use App\Services\TodayDoses;
use App\Support\ApiFormat;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * The Diabetes section: member list, overview of one diabetic member, insulin-only schedule.
 * Another family's member is a 403, a general member of the family a 404 (same as the website).
 */
class DiabetesController extends Controller
{
    public const DISCLAIMER = 'SmartMMS is a reminder and logging tool. It does not calculate or recommend insulin doses and is not a medical device. Follow your doctor\'s prescription.';

    public const STORAGE_HELP = 'Check your insulin label. Unopened insulin is usually kept in a fridge (2-8 C); in-use insulin is usually at room temperature. Adjust the limits in box settings.';

    public function index(Request $request, GlucoseStats $stats): JsonResponse
    {
        $this->authorize('viewAny', Member::class);

        $members = Member::query()
            ->where('family_id', $request->user()->family_id)
            ->where('type', Member::TYPE_DIABETIC)
            ->with('device')
            ->orderBy('id')
            ->get();

        return response()->json($members->map(fn (Member $member) => [
            'member' => (new MemberResource($member))->resolve($request),
            'latest' => $this->reading($request, $stats->latest($member), $member),
        ])->values()->all());
    }

    public function show(Request $request, Member $member, TodayDoses $today, GlucoseStats $stats): JsonResponse
    {
        $this->open($member);

        $card = $today->forMember($member, $member->device);
        $doses = $card['doses']
            ->map(function (array $dose) use ($member) {
                $dose['log']->setRelation('member', $member);

                return $dose;
            })
            ->groupBy(fn (array $dose) => $dose['medicine']->isInsulin() ? 'insulin' : 'other');

        $present = fn (string $group) => $doses->get($group, collect())
            ->map(fn (array $dose) => (new DoseResource($dose['log']))->resolve($request))
            ->values()->all();

        return response()->json([
            'member' => (new MemberResource($member))->resolve($request),
            'today_text' => now($card['timezone'])->format('l, j F'),
            'latest' => $this->reading($request, $stats->latest($member), $member),
            'stats' => self::stats($stats->summary($member, now()->subDays(7))),
            'doses' => ['insulin' => $present('insulin'), 'other' => $present('other')],
            'storage' => self::storage($member->device),
            'disclaimer' => self::DISCLAIMER,
        ]);
    }

    public function insulin(Request $request, Member $member): JsonResponse
    {
        $this->open($member);

        $medicines = Medicine::query()
            ->with('schedules')
            ->where('member_id', $member->id)
            ->where('kind', Medicine::KIND_INSULIN)
            ->orderByDesc('active')
            ->orderBy('slot')
            ->orderBy('id')
            ->get()
            ->each(fn (Medicine $medicine) => $medicine->setRelation('member', $member));

        return response()->json(MedicineResource::collection($medicines)->resolve($request));
    }

    /**
     * Website numbers renamed for the app.
     *
     * @param  array<string, mixed>  $summary  GlucoseStats::summary()
     * @return array<string, mixed>
     */
    public static function stats(array $summary): array
    {
        return [
            'average' => $summary['average'],
            'in_range_percent' => $summary['in_range_percent'],
            'count' => $summary['count'],
            'lowest' => $summary['lowest'],
            'highest' => $summary['highest'],
            'low_count' => $summary['low'],
            'high_count' => $summary['high'],
        ];
    }

    /**
     * @return array<string, mixed>|null
     */
    public static function storage(?Device $device): ?array
    {
        if ($device === null) {
            return null;
        }

        return [
            'box' => BoxBriefResource::fields($device),
            'monitor' => (bool) $device->temp_monitor,
            'temp_c' => $device->last_temp_c,
            'temp_min' => (float) $device->temp_min,
            'temp_max' => (float) $device->temp_max,
            'temperature' => ApiFormat::temperature($device),
            'help' => self::STORAGE_HELP,
        ];
    }

    /**
     * @return array<string, mixed>|null
     */
    private function reading(Request $request, ?GlucoseReading $reading, Member $member): ?array
    {
        if ($reading === null) {
            return null;
        }

        $reading->setRelation('member', $member);

        return (new GlucoseReadingResource($reading->loadMissing('enteredBy')))->resolve($request);
    }

    private function open(Member $member): void
    {
        $this->authorize('view', $member);

        abort_unless($member->isDiabetic(), 404);
    }
}
