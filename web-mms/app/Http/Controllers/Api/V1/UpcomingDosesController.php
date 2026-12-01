<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\DoseResource;
use App\Models\DoseLog;
use App\Models\Member;
use App\Support\ApiFormat;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * GET /api/v1/doses/upcoming?hours=48
 *
 * The open doses (waiting or snoozed) of the next hours, for the phone's own reminders and the home
 * screen widget: the phone schedules a local notification for each, so a reminder shows on time even
 * without Firebase or internet. Same member scoping and the same "switched off" rules as the board.
 *
 * Doses are made for today and tomorrow (box local days) every hour, so the last part of a long window
 * may not exist yet; the phone asks again whenever it opens.
 */
class UpcomingDosesController extends Controller
{
    private const DEFAULT_HOURS = 48;

    private const MAX_HOURS = 72;

    /** A dose that came due a little while ago is still worth a reminder. */
    private const LOOK_BACK_HOURS = 3;

    public function __invoke(Request $request): JsonResponse
    {
        $hours = max(1, min(self::MAX_HOURS, $request->integer('hours', self::DEFAULT_HOURS)));
        $now = now();

        $memberIds = Member::query()
            ->visibleTo($request->user())
            ->whereHas('family', fn ($family) => $family->where('active', true))
            ->pluck('members.id');

        $doses = DoseLog::query()
            ->with(['schedule.medicine', 'member.device'])
            ->whereIn('member_id', $memberIds)
            ->whereIn('status', [DoseLog::STATUS_PENDING, DoseLog::STATUS_SNOOZED])
            ->where('scheduled_for', '>=', $now->copy()->subHours(self::LOOK_BACK_HOURS))
            ->where('scheduled_for', '<=', $now->copy()->addHours($hours))
            ->whereHas('schedule', fn ($schedule) => $schedule
                ->where('enabled', true)
                ->whereHas('medicine', fn ($medicine) => $medicine->where('active', true)))
            ->orderBy('scheduled_for')
            ->orderBy('id')
            ->get();

        return response()->json([
            'doses' => $doses->map(fn (DoseLog $dose) => (new DoseResource($dose))->resolve($request))->values()->all(),
            'now' => ApiFormat::utc($now),
        ]);
    }
}
