<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Mobile API: while a temporary password is in use, only "who am I", "change password" and "log out" work.
 */
class EnsureApiPasswordChanged
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->must_change_password) {
            return response()->json([
                'message' => 'Please choose your own password before you continue.',
                'code' => 'must_change_password',
            ], 403);
        }

        return $next($request);
    }
}
