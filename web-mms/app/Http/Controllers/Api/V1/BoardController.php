<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\DoseResource;
use App\Http\Resources\V1\MemberResource;
use App\Models\Member;
use App\Services\BoardAlerts;
use App\Services\TodayDoses;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * The family board (home screen): today's doses of every member and the alert strip.
 */
class BoardController extends Controller
{
    /**
     * BoardAlerts icon => alert type for the app.
     */
    private const ALERT_TYPES = [
        '🌡️' => 'temperature',
        '✖' => 'missed',
        '🩸' => 'glucose',
        '📶' => 'offline',
    ];

    public function __invoke(Request $request, TodayDoses $today, BoardAlerts $alerts): JsonResponse
    {
        $members = Member::query()
            ->where('family_id', $request->user()->family_id)
            ->with('device')
            ->orderBy('id')
            ->get();

        $cards = $members->map(fn (Member $member) => $today->forMember($member, $member->device));
        $timezone = $today->timezoneFor($members->first()?->device);

        return response()->json([
            'today_text' => now($timezone)->format('l, j F'),
            'alerts' => collect($alerts->build($cards))->map(fn (array $alert) => [
                'tone' => $alert['tone'],
                'type' => self::ALERT_TYPES[$alert['icon']] ?? 'other',
                'message' => $alert['text'],
            ])->values()->all(),
            'members' => $cards->map(function (array $card) use ($request) {
                $member = $card['member'];

                return [
                    'member' => (new MemberResource($member))->resolve($request),
                    'doses' => $card['doses']->map(function (array $dose) use ($member, $request) {
                        $log = $dose['log'];
                        $log->setRelation('member', $member);

                        return (new DoseResource($log))->resolve($request);
                    })->values()->all(),
                    'taken' => $card['taken'],
                    'total' => $card['total'],
                ];
            })->values()->all(),
        ]);
    }
}
