<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Controllers\Family\GlucoseController as WebGlucoseController;
use App\Http\Requests\Api\V1\GlucoseApiRequest;
use App\Http\Resources\V1\GlucoseReadingResource;
use App\Models\GlucoseReading;
use App\Models\Member;
use App\Services\GlucoseStats;
use App\Services\TodayDoses;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Glucose log of a diabetic member: list with chart data, add, change, delete, CSV.
 */
class GlucoseController extends Controller
{
    /**
     * Windows the app can show (the website's page offers the same three).
     *
     * @var list<int>
     */
    private const WINDOWS = [7, 14, 30];

    private const VERY_LOW = 54;

    private const VERY_HIGH = 400;

    public const SAFETY_NOTE = 'This number is far outside the usual range. If the person feels unwell, call their doctor or the emergency number.';

    public function __construct(private readonly GlucoseStats $stats, private readonly TodayDoses $today)
    {
    }

    public function index(Request $request, Member $member): JsonResponse
    {
        $this->open($member);

        $days = in_array($request->integer('days', 7), self::WINDOWS, true) ? $request->integer('days', 7) : 7;
        $from = now()->subDays($days);
        $timezone = $this->today->timezoneFor($member->device);

        $readings = $this->stats->window($member, $from)
            ->with('enteredBy')
            ->orderByDesc('measured_at')
            ->orderByDesc('id')
            ->paginate(20);

        $chart = $this->stats->window($member, $from)
            ->orderBy('measured_at')
            ->orderBy('id')
            ->limit(1000)
            ->get()
            ->map(fn (GlucoseReading $reading) => [
                'local' => $reading->measured_at->copy()->setTimezone($timezone)->format('Y-m-d\TH:i'),
                'value' => $reading->value_mgdl,
                'level' => $reading->level($member),
            ])
            ->values()
            ->all();

        return response()->json([
            'days' => $days,
            'stats' => DiabetesController::stats($this->stats->summary($member, $from)),
            'chart' => $chart,
            'target' => ['low' => (int) $member->glucose_low, 'high' => (int) $member->glucose_high],
            'data' => collect($readings->items())->map(function (GlucoseReading $reading) use ($member, $request) {
                $reading->setRelation('member', $member);

                return (new GlucoseReadingResource($reading))->resolve($request);
            })->values()->all(),
            'meta' => [
                'current_page' => $readings->currentPage(),
                'last_page' => $readings->lastPage(),
                'per_page' => $readings->perPage(),
                'total' => $readings->total(),
            ],
        ]);
    }

    public function store(GlucoseApiRequest $request, Member $member): JsonResponse
    {
        $this->open($member);
        $this->authorize('create', [GlucoseReading::class, $member]);

        $reading = new GlucoseReading($request->readingData());
        $reading->member_id = $member->id;
        $reading->entered_by = $request->user()->id;
        $reading->save();

        return response()->json($this->saved($request, $reading), 201);
    }

    public function update(GlucoseApiRequest $request, GlucoseReading $reading): JsonResponse
    {
        $this->authorize('update', $reading);
        $this->open($reading->member);

        $reading->update($request->readingData());

        return response()->json($this->saved($request, $reading));
    }

    public function destroy(GlucoseReading $reading): Response
    {
        $this->authorize('delete', $reading);

        $reading->delete();

        return response()->noContent();
    }

    /**
     * The website's CSV download, unchanged.
     */
    public function export(Request $request, Member $member): StreamedResponse
    {
        return app(WebGlucoseController::class)->export($request, $member);
    }

    /**
     * @return array{reading: array<string, mixed>, safety_note: ?string}
     */
    private function saved(Request $request, GlucoseReading $reading): array
    {
        $reading = $reading->fresh(['member.device', 'enteredBy']);

        return [
            'reading' => (new GlucoseReadingResource($reading))->resolve($request),
            'safety_note' => $reading->value_mgdl < self::VERY_LOW || $reading->value_mgdl > self::VERY_HIGH
                ? self::SAFETY_NOTE
                : null,
        ];
    }

    private function open(Member $member): void
    {
        $this->authorize('view', $member);

        abort_unless($member->isDiabetic(), 404);
    }
}
