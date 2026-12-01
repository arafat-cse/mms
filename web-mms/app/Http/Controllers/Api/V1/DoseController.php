<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\DoseResource;
use App\Models\DoseLog;
use App\Services\DoseActions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Close a dose from the phone: "Taken" or "Missed" (the same as pressing the box button).
 * The box hears about it at its next sync and stops its buzzer and light.
 */
class DoseController extends Controller
{
    public function confirm(Request $request, DoseLog $dose, DoseActions $actions): JsonResponse
    {
        $this->authorize('update', $dose);

        return $this->present($request, $actions->confirm($dose));
    }

    public function miss(Request $request, DoseLog $dose, DoseActions $actions): JsonResponse
    {
        $this->authorize('update', $dose);

        return $this->present($request, $actions->miss($dose));
    }

    private function present(Request $request, DoseLog $dose): JsonResponse
    {
        $dose->load(['schedule.medicine', 'member.device']);

        return response()->json((new DoseResource($dose))->resolve($request));
    }
}
