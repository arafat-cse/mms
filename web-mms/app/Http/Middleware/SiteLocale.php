<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Public website only: English (default) or Bangla, chosen with the switch in the header
 * (GET /language/{locale}) and kept in the session. The family and company areas stay English.
 */
class SiteLocale
{
    public const SUPPORTED = ['en', 'bn'];

    public const SESSION_KEY = 'site_locale';

    public function handle(Request $request, Closure $next): Response
    {
        $locale = $request->hasSession() ? $request->session()->get(self::SESSION_KEY, 'en') : 'en';
        $previous = app()->getLocale();
        app()->setLocale(in_array($locale, self::SUPPORTED, true) ? $locale : 'en');

        try {
            return $next($request);
        } finally {
            app()->setLocale($previous);
        }
    }
}
