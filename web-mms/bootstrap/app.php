<?php

use App\Http\Middleware\ApiLocale;
use App\Http\Middleware\DeviceTokenAuth;
use App\Http\Middleware\EnsureApiFamilyUser;
use App\Http\Middleware\EnsureApiPasswordChanged;
use App\Http\Middleware\EnsureActiveUser;
use App\Http\Middleware\EnsureRole;
use App\Http\Middleware\ForcePasswordChange;
use Illuminate\Contracts\Auth\Middleware\AuthenticatesRequests;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use App\Support\Bangla;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware) {
        $middleware->alias([
            'role' => EnsureRole::class,
            'company' => \App\Http\Middleware\EnsureCompanyArea::class,
            'active' => EnsureActiveUser::class,
            'must.change.password' => ForcePasswordChange::class,
            'device.token' => DeviceTokenAuth::class,
            'api.family' => EnsureApiFamilyUser::class,
            'api.password.changed' => EnsureApiPasswordChanged::class,
            'api.locale' => ApiLocale::class,
            'site.locale' => \App\Http\Middleware\SiteLocale::class,
        ]);

        // Mobile API language must wrap the login check and the throttle too ("Unauthenticated." in Bangla).
        $middleware->prependToPriorityList(AuthenticatesRequests::class, ApiLocale::class);

        // Guests go to the login page of the area they tried to open.
        $middleware->redirectGuestsTo(fn (Request $request) => $request->is('admin', 'admin/*')
            ? route('admin.login')
            : route('login'));

        // Already logged-in users who open a login page go to their own home.
        $middleware->redirectUsersTo(fn (Request $request) => $request->user()->homeUrl());
    })
    ->withExceptions(function (Exceptions $exceptions) {
        // The box may not send "Accept: application/json"; API errors must still be JSON, never a redirect.
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request, Throwable $e) => $request->is('api/*') || $request->expectsJson()
        );

        // Mobile API: a missing record is a short "Not found." (never the model class name).
        $exceptions->render(function (NotFoundHttpException $e, Request $request) {
            if ($request->is('api/v1/*')) {
                $bangla = ApiLocale::fromHeader($request->header('Accept-Language')) === 'bn';

                return response()->json(['message' => $bangla ? Bangla::text('Not found.') : 'Not found.'], 404);
            }

            return null;
        });
    })->create();
