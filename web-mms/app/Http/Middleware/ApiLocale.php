<?php

namespace App\Http\Middleware;

use App\Support\Bangla;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Mobile API (/api/v1): "Accept-Language: bn" gives Bangla texts, anything else English.
 * The locale is set only for this request and put back afterwards; the website is never affected.
 */
class ApiLocale
{
    public const SUPPORTED = ['en', 'bn'];

    public static function fromHeader(?string $header): string
    {
        $first = strtolower(trim(explode(',', (string) $header)[0]));
        $first = trim(explode(';', $first)[0]);

        return str_starts_with($first, 'bn') ? 'bn' : 'en';
    }

    public function handle(Request $request, Closure $next): Response
    {
        $locale = self::fromHeader($request->header('Accept-Language'));
        $previous = app()->getLocale();

        app()->setLocale($locale);

        try {
            $response = $next($request);
        } finally {
            app()->setLocale($previous);
        }

        return $locale === 'bn' ? Bangla::response($response) : $response;
    }
}
