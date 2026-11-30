<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * The company area (/admin): super admin and admin. An admin may look at everything and create
 * (families, boxes, handling account requests) but never edit or delete.
 */
class EnsureCompanyArea
{
    /**
     * Routes an admin may use besides plain pages. Everything else that changes data is super admin only.
     */
    public const ADMIN_ALLOWED = [
        'admin.families.create',
        'admin.families.store',
        'admin.devices.create',
        'admin.devices.store',
        'admin.devices.sheet',
        'admin.requests.approve.form',
        'admin.requests.approve',
        'admin.requests.reject',
    ];

    /**
     * Pages that are only there to change something (edit forms): not for an admin.
     */
    public const SUPER_ADMIN_PAGES = [
        'admin.families.edit',
        'admin.devices.edit',
        'admin.logins.index',
        'admin.logins.create',
    ];

    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user === null || ! $user->isCompany()) {
            abort(403);
        }

        if ($user->isAdmin()) {
            $name = (string) $request->route()?->getName();

            if (in_array($name, self::SUPER_ADMIN_PAGES, true)
                || (! $request->isMethodSafe() && ! in_array($name, self::ADMIN_ALLOWED, true))) {
                abort(403, 'Only the super admin can change or delete this.');
            }
        }

        return $next($request);
    }
}
