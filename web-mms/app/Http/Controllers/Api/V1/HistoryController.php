<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Controllers\Family\HistoryController as WebHistoryController;
use App\Http\Requests\Family\HistoryFilterRequest;
use App\Http\Resources\V1\DoseResource;
use App\Models\DoseLog;
use App\Models\Member;
use App\Services\HistoryReport;
use App\Services\TodayDoses;
use Illuminate\Http\JsonResponse;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Dose history with the website's filters, plus the same CSV download.
 */
class HistoryController extends Controller
{
    private const PER_PAGE = 25;

    public function index(HistoryFilterRequest $request, HistoryReport $report): JsonResponse
    {
        $this->authorize('viewAny', Member::class);

        $members = $report->members($request->user()->family);
        $filters = $request->filters($report, $members);
        $query = $report->query($members, $filters);

        $logs = (clone $query)
            ->orderByDesc('scheduled_for')
            ->orderByDesc('id')
            ->paginate(self::PER_PAGE);

        $summary = $report->summary($query);

        return response()->json([
            'summary' => [
                'taken' => $summary['confirmed'],
                'missed' => $summary['missed'],
                'snoozed' => $summary['snoozed'],
                'pending' => $summary['pending'],
                'open' => $summary['snoozed'] + $summary['pending'],
                'on_time_percent' => $summary['rate'],
                'total' => $summary['total'],
            ],
            'filters' => $filters,
            'data' => collect($logs->items())->map(
                fn (DoseLog $log) => (new DoseResource($log))->resolve($request)
            )->values()->all(),
            'meta' => [
                'current_page' => $logs->currentPage(),
                'last_page' => $logs->lastPage(),
                'per_page' => $logs->perPage(),
                'total' => $logs->total(),
            ],
        ]);
    }

    /**
     * The website's CSV download, unchanged (same filters, same columns).
     */
    public function export(HistoryFilterRequest $request, HistoryReport $report, TodayDoses $today): StreamedResponse
    {
        return app(WebHistoryController::class)->export($request, $report, $today);
    }
}
