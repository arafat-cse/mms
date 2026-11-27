<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\SaveMedicineApiRequest;
use App\Http\Requests\Api\V1\UpdateMedicineApiRequest;
use App\Http\Resources\V1\MedicineResource;
use App\Http\Resources\V1\MemberResource;
use App\Models\Medicine;
use App\Models\Member;
use App\Models\Schedule;
use App\Services\MedicineService;
use App\Services\SlotAllocator;
use App\Services\WeeklyTimetable;
use App\Support\ScheduleSummary;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\ValidationException;

/**
 * Medicines of a member, the add-medicine wizard (one call), edit, switch off/on, delete.
 */
class MedicineController extends Controller
{
    public function __construct(
        private readonly MedicineService $medicines,
        private readonly SlotAllocator $slots,
    ) {
    }

    /**
     * One member's medicines with their dose times and the week at a glance. Without ?member the first member.
     */
    public function index(Request $request, WeeklyTimetable $timetable): JsonResponse
    {
        $this->authorize('viewAny', Medicine::class);

        $members = Member::query()
            ->where('family_id', $request->user()->family_id)
            ->with('device')
            ->orderBy('id')
            ->get();

        if ($members->isEmpty()) {
            return response()->json([
                'message' => 'Add a family member first. Then you can add their medicines.',
                'member' => null,
                'medicines' => [],
                'week' => ['rows' => []],
            ]);
        }

        if ($request->filled('member') && $members->firstWhere('id', $request->integer('member')) === null) {
            $other = Member::query()->find($request->integer('member'));
            abort_if($other === null, 404);
            $this->authorize('view', $other);
        }

        $member = $members->firstWhere('id', $request->integer('member')) ?? $members->first();

        $medicines = Medicine::query()
            ->with('schedules')
            ->where('member_id', $member->id)
            ->orderByDesc('active')
            ->orderBy('slot')
            ->orderBy('id')
            ->get()
            ->each(fn (Medicine $medicine) => $medicine->setRelation('member', $member));

        return response()->json([
            'member' => (new MemberResource($member))->resolve($request),
            'medicines' => MedicineResource::collection($medicines)->resolve($request),
            'week' => ['rows' => array_map(fn (array $row) => [
                'time' => $row['time'],
                'days' => array_map(fn (array $schedules) => array_map(fn (Schedule $schedule) => [
                    'medicine_id' => $schedule->medicine_id,
                    'name' => $schedule->medicine->name,
                    'slot' => $schedule->medicine->slot,
                ], $schedules), array_values($row['days'])),
            ], $timetable->forMember($member))],
        ]);
    }

    /**
     * The compartment picker: every compartment of the member's box with what is already inside.
     */
    public function compartments(Member $member): JsonResponse
    {
        $this->authorize('view', $member);

        $device = $member->device;

        if ($device === null) {
            return response()->json([]);
        }

        $contents = $this->slots->contents($member);

        $list = [];
        foreach ($device->slotLabels() as $number => $label) {
            $list[] = ['number' => $number, 'label' => $label, 'contents' => $contents[$number] ?? []];
        }

        return response()->json($list);
    }

    public function store(SaveMedicineApiRequest $request): JsonResponse
    {
        $this->authorize('create', Medicine::class);

        $member = Member::query()->findOrFail($request->integer('member_id'));
        $this->authorize('update', $member);

        $schedule = $request->scheduleData();
        $medicine = $this->medicines->create($member, $request->medicineData(), $request->times(), $schedule);

        return response()->json([
            'medicine' => $this->present($request, $medicine),
            'summary' => ScheduleSummary::describe(
                $member->name,
                $member->device()->exists(),
                $request->times(),
                $medicine->slot,
                $schedule['days_mask']
            ),
        ], 201);
    }

    public function show(Request $request, Medicine $medicine): JsonResponse
    {
        $this->authorize('view', $medicine);

        return response()->json($this->present($request, $medicine));
    }

    public function update(UpdateMedicineApiRequest $request, Medicine $medicine): JsonResponse
    {
        $this->authorize('update', $medicine);

        $this->medicines->update($medicine, $request->medicineData());

        return response()->json($this->present($request, $medicine));
    }

    /**
     * Switch off (the box stops reminding) or on again. Switching on needs the compartment to be usable.
     */
    public function toggle(Request $request, Medicine $medicine): JsonResponse
    {
        $this->authorize('update', $medicine);

        try {
            $this->medicines->setActive($medicine, ! $medicine->active);
        } catch (ValidationException $exception) {
            throw ValidationException::withMessages([
                'slot' => $exception->errors()['slot'][0].' Choose another compartment for this medicine first.',
            ]);
        }

        return response()->json($this->present($request, $medicine));
    }

    public function destroy(Medicine $medicine): Response
    {
        $this->authorize('delete', $medicine);

        $medicine->delete();

        return response()->noContent();
    }

    /**
     * @return array<string, mixed>
     */
    private function present(Request $request, Medicine $medicine): array
    {
        $medicine = $medicine->fresh(['schedules', 'member.device']);

        return (new MedicineResource($medicine))->resolve($request);
    }
}
