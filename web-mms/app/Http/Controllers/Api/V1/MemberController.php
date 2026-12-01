<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\SaveMemberApiRequest;
use App\Http\Resources\V1\BoxBriefResource;
use App\Http\Resources\V1\MemberResource;
use App\Models\Device;
use App\Models\Member;
use App\Services\FamilyProvisioner;
use App\Support\LoginCredentials;
use App\Support\MemberColors;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;

/**
 * Family members. Same rules as the website's Members page: the family comes from the login, any login may
 * give a free box, taking a box away or removing a member is for the owner.
 */
class MemberController extends Controller
{
    public function __construct(private readonly FamilyProvisioner $provisioner)
    {
    }

    /**
     * Suggestions for the "relation" field (the website shows the same list).
     */
    private const RELATIONS = ['mother', 'father', 'son', 'daughter', 'grandmother', 'grandfather', 'brother', 'sister', 'husband', 'wife', 'other'];

    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Member::class);

        $members = Member::query()
            ->visibleTo($request->user())
            ->with(['device', 'login'])
            ->orderBy('id')
            ->get();

        return response()->json(MemberResource::collection($members)->resolve($request));
    }

    public function formOptions(Request $request): JsonResponse
    {
        $member = null;

        if ($request->filled('member')) {
            $member = Member::query()->findOrFail($request->integer('member'));
            $this->authorize('update', $member);
        } else {
            $this->authorize('create', Member::class);
        }

        // A member login cannot give or take boxes: it only gets the box it already has.
        $boxes = $request->user()->isMemberLogin()
            ? Device::query()->where('member_id', $member?->id ?? 0)->get()
            : Device::query()
            ->where('family_id', $request->user()->currentFamilyId())
            ->where(function ($query) use ($member) {
                $query->whereNull('member_id');

                if ($member !== null) {
                    $query->orWhere('member_id', $member->id);
                }
            })
            ->orderBy('serial')
            ->get();

        return response()->json([
            'colors' => array_keys(MemberColors::PALETTE),
            'relations' => self::RELATIONS,
            'diabetes_types' => Member::DIABETES_TYPES,
            'free_boxes' => $boxes->map(fn (Device $device) => BoxBriefResource::fields($device))->values()->all(),
        ]);
    }

    public function show(Request $request, Member $member): JsonResponse
    {
        $this->authorize('view', $member);

        return response()->json((new MemberResource($member->load(['device', 'login'])))->resolve($request));
    }

    public function store(SaveMemberApiRequest $request): JsonResponse
    {
        $this->authorize('create', Member::class);

        [$member, $newLogin] = DB::transaction(function () use ($request) {
            $member = new Member($this->attributes($request));
            $member->family_id = $request->user()->currentFamilyId();
            $member->save();

            $this->syncBox($request, $member);

            return [$member, $this->createLogin($request, $member)];
        });

        return response()->json($this->payload($request, $member, $newLogin), 201);
    }

    public function update(SaveMemberApiRequest $request, Member $member): JsonResponse
    {
        $this->authorize('update', $member);

        $newLogin = DB::transaction(function () use ($request, $member) {
            $member->update($this->attributes($request));

            $this->syncBox($request, $member);

            return $this->createLogin($request, $member);
        });

        return response()->json($this->payload($request, $member, $newLogin));
    }

    public function destroy(Member $member): Response
    {
        $this->authorize('delete', $member);

        $member->delete();

        return response()->noContent();
    }

    /**
     * The member's own login, when the owner asked for one (the request already checked owner, email and
     * that the member has none yet). Null when no login was asked for.
     *
     * @return array{login: array<string, mixed>, temporary_password: string, message: string}|null
     */
    private function createLogin(SaveMemberApiRequest $request, Member $member): ?array
    {
        if (! $request->wantsLogin()) {
            return null;
        }

        $result = $this->provisioner->createMemberLogin($member, $request->input('login_email'), $request->input('login_password'));

        return LoginCredentials::forApi($member->family->name, $result['user'], $result['password']);
    }

    /**
     * The member JSON; `new_login` (shown once) only when a login was just created.
     *
     * @param  array<string, mixed>|null  $newLogin
     * @return array<string, mixed>
     */
    private function payload(Request $request, Member $member, ?array $newLogin): array
    {
        $json = (new MemberResource($member->fresh(['device', 'login'])))->resolve($request);

        if ($newLogin !== null) {
            $json['new_login'] = $newLogin;
        }

        return $json;
    }

    /**
     * @return array<string, mixed>
     */
    private function attributes(SaveMemberApiRequest $request): array
    {
        $attributes = [
            'name' => $request->input('name'),
            'relation' => $request->input('relation'),
            'age' => $request->input('age'),
            'color' => $request->input('color'),
            'notes' => $request->input('notes'),
            'type' => $request->isDiabetic() ? Member::TYPE_DIABETIC : Member::TYPE_GENERAL,
            'diabetes_type' => $request->isDiabetic() ? $request->input('diabetes_type') : null,
        ];

        // Targets are only changed for a diabetic member; a general member keeps what was saved before.
        if ($request->isDiabetic()) {
            $attributes['glucose_low'] = (int) ($request->input('glucose_low') ?: 70);
            $attributes['glucose_high'] = (int) ($request->input('glucose_high') ?: 180);
        }

        return $attributes;
    }

    /**
     * Same as the website: any login may give a free box; taking one away or swapping is owner-only.
     */
    private function syncBox(SaveMemberApiRequest $request, Member $member): void
    {
        if ($request->user()->isMemberLogin()) {
            return; // boxes are given and taken by the owner / whole-family logins only
        }

        $chosen = $request->input('device_id') !== null ? (int) $request->input('device_id') : null;
        $current = Device::query()->where('member_id', $member->id)->first();

        if ($current !== null && $current->id === $chosen) {
            return;
        }

        if ($current !== null) {
            $this->authorize('unassign', $current);
            $current->update(['member_id' => null]);
        }

        if ($chosen !== null) {
            $device = Device::query()->findOrFail($chosen);
            $this->authorize('assign', $device);
            $device->update(['member_id' => $member->id]);
        }
    }
}
