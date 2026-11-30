<?php

namespace App\Http\Controllers\Family;

use App\Http\Controllers\Controller;
use App\Models\Member;
use App\Services\BoardAlerts;
use App\Services\TodayDoses;
use Illuminate\Contracts\View\View;
use Illuminate\Http\Request;

class BoardController extends Controller
{
    public function index(Request $request, TodayDoses $today, BoardAlerts $alerts): View
    {
        $family = $request->user()->currentFamily();

        // A member login sees only its own member's card (and only that member's alerts).
        $members = Member::query()
            ->visibleTo($request->user())
            ->with('device')
            ->orderBy('id')
            ->get();

        $cards = $members->map(fn (Member $member) => $today->forMember($member, $member->device));

        // The date line uses the first box's timezone (all boxes of a family are normally in the same one).
        $timezone = $today->timezoneFor($members->first()?->device);

        return view('family.board', [
            'family' => $family,
            'cards' => $cards,
            'alerts' => $alerts->build($cards),
            'todayText' => now($timezone)->format('l, j F'),
        ]);
    }
}
