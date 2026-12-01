<?php

namespace App\Http\Controllers\Family;

use App\Http\Controllers\Controller;
use App\Models\DoseLog;
use App\Services\DoseActions;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

/**
 * "Taken" / "Missed" buttons on the family board: the same as pressing the box button.
 * The box hears about it at its next sync and stops its buzzer and light.
 */
class DoseController extends Controller
{
    public function confirm(Request $request, DoseLog $dose, DoseActions $actions): RedirectResponse
    {
        $this->authorize('update', $dose);

        return $this->run(fn () => $actions->confirm($dose), 'Marked as taken. Good job!');
    }

    public function miss(Request $request, DoseLog $dose, DoseActions $actions): RedirectResponse
    {
        $this->authorize('update', $dose);

        return $this->run(fn () => $actions->miss($dose), 'Marked as missed.');
    }

    private function run(callable $action, string $message): RedirectResponse
    {
        try {
            $action();
        } catch (ValidationException $e) {
            return back()->with('error', $e->validator->errors()->first());
        }

        return back()->with('success', $message);
    }
}
