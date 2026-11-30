<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateBoxSettingsApiRequest;
use App\Http\Resources\V1\BoxResource;
use App\Models\Device;
use App\Models\Member;
use App\Support\TimezoneOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/**
 * The family's boxes: live status, settings, give to / take away from a member, test.
 */
class BoxController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Device::class);

        $free = $this->membersWithoutBox($request);

        $boxes = Device::query()
            ->visibleTo($request->user())
            ->with('member')
            ->orderBy('serial')
            ->get();

        return response()->json($boxes->map(
            fn (Device $device) => (new BoxResource($device))->withFreeMembers($free)->resolve($request)
        )->values()->all());
    }

    public function show(Request $request, Device $device): JsonResponse
    {
        $this->authorize('view', $device);

        return response()->json($this->present($request, $device));
    }

    public function timezones(): JsonResponse
    {
        $list = [];
        foreach (TimezoneOptions::all() as $offset => $label) {
            $list[] = ['offset_min' => $offset, 'label' => $label];
        }

        return response()->json($list);
    }

    /**
     * Settings and compartment names. "slot_labels" is a list (first = compartment 1); "" = default name.
     */
    public function update(UpdateBoxSettingsApiRequest $request, Device $device): JsonResponse
    {
        $this->authorize('update', $device);

        $device->update($request->settings() + ['slot_labels' => $request->slotLabels()]);

        return response()->json($this->present($request, $device));
    }

    public function assign(Request $request, Device $device): JsonResponse
    {
        $this->authorize('assign', $device);

        $data = $request->validate([
            'member_id' => [
                'required', 'integer',
                Rule::exists('members', 'id')->where('family_id', $request->user()->currentFamilyId()),
            ],
        ], [
            'member_id.required' => 'Please choose who gets this box.',
            'member_id.exists' => 'Please choose one of your family members.',
        ]);

        $member = Member::query()->findOrFail($data['member_id']);

        if (Device::query()->where('member_id', $member->id)->exists()) {
            throw ValidationException::withMessages(['member_id' => "{$member->name} already has a box."]);
        }

        $device->update(['member_id' => $member->id]);

        return response()->json($this->present($request, $device));
    }

    public function unassign(Request $request, Device $device): JsonResponse
    {
        $this->authorize('unassign', $device);

        $device->update(['member_id' => null]);

        return response()->json($this->present($request, $device));
    }

    public function test(Request $request, Device $device): JsonResponse
    {
        $this->authorize('test', $device);

        $device->update(['pending_command' => 'test']);

        return response()->json($this->present($request, $device));
    }

    /**
     * @return array<string, mixed>
     */
    private function present(Request $request, Device $device): array
    {
        return (new BoxResource($device->fresh('member')))
            ->withFreeMembers($this->membersWithoutBox($request))
            ->resolve($request);
    }

    /**
     * @return Collection<int, Member>
     */
    private function membersWithoutBox(Request $request): Collection
    {
        if ($request->user()->isMemberLogin()) {
            return new Collection; // a member login cannot give boxes away
        }

        return Member::query()
            ->visibleTo($request->user())
            ->whereDoesntHave('device')
            ->orderBy('id')
            ->get();
    }
}
