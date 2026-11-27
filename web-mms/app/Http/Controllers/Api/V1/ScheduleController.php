<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\AddTimesApiRequest;
use App\Http\Requests\Api\V1\UpdateScheduleApiRequest;
use App\Http\Resources\V1\ScheduleResource;
use App\Models\Medicine;
use App\Models\Schedule;
use App\Services\MedicineService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

/**
 * Dose times of a medicine: add more, change one, switch off/on, delete.
 */
class ScheduleController extends Controller
{
    public function __construct(private readonly MedicineService $medicines)
    {
    }

    public function store(AddTimesApiRequest $request, Medicine $medicine): JsonResponse
    {
        $this->authorize('update', $medicine);

        $before = $medicine->schedules()->pluck('id')->all();

        $this->medicines->addTimes($medicine, $request->times(), $request->scheduleData());

        $added = $medicine->schedules()->whereNotIn('id', $before)->orderBy('time')->orderBy('id')->get();

        return response()->json(ScheduleResource::collection($added)->resolve($request), 201);
    }

    public function update(UpdateScheduleApiRequest $request, Schedule $schedule): JsonResponse
    {
        $this->authorize('update', $schedule);

        $this->medicines->updateSchedule($schedule, $request->scheduleAttributes());

        return response()->json((new ScheduleResource($schedule->fresh()))->resolve($request));
    }

    public function toggle(Request $request, Schedule $schedule): JsonResponse
    {
        $this->authorize('update', $schedule);

        $this->medicines->setScheduleEnabled($schedule, ! $schedule->enabled);

        return response()->json((new ScheduleResource($schedule->fresh()))->resolve($request));
    }

    public function destroy(Schedule $schedule): Response
    {
        $this->authorize('delete', $schedule);

        $schedule->delete();

        return response()->noContent();
    }
}
