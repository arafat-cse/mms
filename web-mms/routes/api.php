<?php

use App\Http\Controllers\Api\DeviceSyncController;
use App\Http\Controllers\Api\V1;
use Illuminate\Support\Facades\Route;

// Medicine box (ESP32) API. Authenticated by the X-Device-Token header.
// throttle runs first so wrong tokens are rate limited too.
Route::middleware(['throttle:60,1', 'device.token'])->group(function () {
    Route::post('/device/sync', DeviceSyncController::class)->name('api.device.sync');
});

// Mobile app API for family logins (Flutter app in ../app-mms). Contract: app-mms/API.md.
Route::prefix('v1')->name('api.v1.')->middleware('api.locale')->group(function () {
    Route::post('/auth/login', [V1\AuthController::class, 'login'])->middleware('throttle:10,1')->name('login');

    Route::middleware(['auth:sanctum', 'api.family', 'throttle:120,1'])->group(function () {
        // Allowed while a temporary password is still in use.
        Route::post('/auth/logout', [V1\AuthController::class, 'logout'])->name('logout');
        Route::get('/me', [V1\MeController::class, 'show'])->name('me');
        Route::put('/me/password', [V1\MeController::class, 'password'])->name('me.password');

        Route::middleware('api.password.changed')->group(function () {
            Route::put('/me', [V1\MeController::class, 'update'])->name('me.update');

            Route::get('/board', V1\BoardController::class)->name('board');

            // "Taken" / "Missed" from the phone (notification, widget, home screen). The box is told at its next sync.
            // Open doses of the next hours: the phone schedules its own reminders and fills the widget from it.
            Route::get('/doses/upcoming', V1\UpcomingDosesController::class)->name('doses.upcoming');
            Route::post('/doses/{dose}/confirm', [V1\DoseController::class, 'confirm'])->name('doses.confirm');
            Route::post('/doses/{dose}/miss', [V1\DoseController::class, 'miss'])->name('doses.miss');

            Route::get('/members/form-options', [V1\MemberController::class, 'formOptions'])->name('members.options');
            Route::get('/members', [V1\MemberController::class, 'index'])->name('members.index');
            Route::post('/members', [V1\MemberController::class, 'store'])->name('members.store');
            Route::get('/members/{member}', [V1\MemberController::class, 'show'])->name('members.show');
            Route::put('/members/{member}', [V1\MemberController::class, 'update'])->name('members.update');
            Route::delete('/members/{member}', [V1\MemberController::class, 'destroy'])->name('members.destroy');
            Route::get('/members/{member}/compartments', [V1\MedicineController::class, 'compartments'])->name('members.compartments');
            // Read a prescription photo for the review screen (nothing is saved). Costs money per call, so throttled.
            Route::post('/members/{member}/prescription-scan', V1\PrescriptionScanController::class)
                ->middleware('throttle:prescription-scan')
                ->name('members.prescription-scan');

            Route::get('/medicines', [V1\MedicineController::class, 'index'])->name('medicines.index');
            Route::post('/medicines', [V1\MedicineController::class, 'store'])->name('medicines.store');
            Route::get('/medicines/{medicine}', [V1\MedicineController::class, 'show'])->name('medicines.show');
            Route::put('/medicines/{medicine}', [V1\MedicineController::class, 'update'])->name('medicines.update');
            Route::patch('/medicines/{medicine}/toggle', [V1\MedicineController::class, 'toggle'])->name('medicines.toggle');
            Route::delete('/medicines/{medicine}', [V1\MedicineController::class, 'destroy'])->name('medicines.destroy');

            Route::post('/medicines/{medicine}/times', [V1\ScheduleController::class, 'store'])->name('times.store');
            Route::put('/times/{schedule}', [V1\ScheduleController::class, 'update'])->name('times.update');
            Route::patch('/times/{schedule}/toggle', [V1\ScheduleController::class, 'toggle'])->name('times.toggle');
            Route::delete('/times/{schedule}', [V1\ScheduleController::class, 'destroy'])->name('times.destroy');

            Route::get('/meta/timezones', [V1\BoxController::class, 'timezones'])->name('timezones');
            Route::get('/boxes', [V1\BoxController::class, 'index'])->name('boxes.index');
            Route::get('/boxes/{device}', [V1\BoxController::class, 'show'])->name('boxes.show');
            Route::put('/boxes/{device}', [V1\BoxController::class, 'update'])->name('boxes.update');
            Route::patch('/boxes/{device}/assign', [V1\BoxController::class, 'assign'])->name('boxes.assign');
            Route::patch('/boxes/{device}/unassign', [V1\BoxController::class, 'unassign'])->name('boxes.unassign');
            Route::post('/boxes/{device}/test', [V1\BoxController::class, 'test'])->name('boxes.test');

            Route::get('/history', [V1\HistoryController::class, 'index'])->name('history.index');
            Route::get('/history/export', [V1\HistoryController::class, 'export'])->name('history.export');

            Route::get('/diabetes', [V1\DiabetesController::class, 'index'])->name('diabetes.index');
            Route::get('/diabetes/{member}', [V1\DiabetesController::class, 'show'])->name('diabetes.show');
            Route::get('/diabetes/{member}/insulin', [V1\DiabetesController::class, 'insulin'])->name('diabetes.insulin');
            Route::get('/diabetes/{member}/glucose', [V1\GlucoseController::class, 'index'])->name('glucose.index');
            Route::get('/diabetes/{member}/glucose/export', [V1\GlucoseController::class, 'export'])->name('glucose.export');
            Route::post('/diabetes/{member}/glucose', [V1\GlucoseController::class, 'store'])->name('glucose.store');
            Route::put('/glucose/{reading}', [V1\GlucoseController::class, 'update'])->name('glucose.update');
            Route::delete('/glucose/{reading}', [V1\GlucoseController::class, 'destroy'])->name('glucose.destroy');

            Route::get('/logins', [V1\LoginController::class, 'index'])->name('logins.index');
            Route::post('/logins', [V1\LoginController::class, 'store'])->name('logins.store');
            Route::patch('/logins/{user}/toggle', [V1\LoginController::class, 'toggle'])->name('logins.toggle');
            Route::post('/logins/{user}/reset-password', [V1\LoginController::class, 'resetPassword'])->name('logins.reset');

            // Push alerts: the phone's Firebase token and language.
            Route::post('/push-tokens', [V1\PushTokenController::class, 'store'])->name('push-tokens.store');
            Route::delete('/push-tokens', [V1\PushTokenController::class, 'destroy'])->name('push-tokens.destroy');
        });
    });
});
