<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Http\Middleware\SiteLocale;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/**
 * The English | বাংলা switch on the public website. Remembers the choice and goes back to the same page.
 */
class LanguageController extends Controller
{
    public function __invoke(Request $request, string $locale): RedirectResponse
    {
        abort_unless(in_array($locale, SiteLocale::SUPPORTED, true), 404);

        $request->session()->put(SiteLocale::SESSION_KEY, $locale);

        // Only go back to a page of this website; anything else lands on the start page.
        $back = url()->previous();
        $sameSite = str_starts_with($back, url('/'));

        return redirect()->to($sameSite && $back !== url()->current() ? $back : route('home'));
    }
}
