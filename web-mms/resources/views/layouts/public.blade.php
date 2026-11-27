@extends('layouts.base')

@push('head')
    {{-- Hind Siliguri reads well in Bangla and English; Fraunces gives the headings a printed, human feel. --}}
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,600;9..144,700&family=Hind+Siliguri:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        .site { font-family: "Hind Siliguri", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif; background: #f7f5f0; }
        .site .font-display { font-family: "Fraunces", Georgia, "Times New Roman", serif; font-optical-sizing: auto; letter-spacing: -0.01em; }
        .site .bn { font-family: "Hind Siliguri", sans-serif; }
        /* Fraunces has no Bangla letters: Bangla pages use Hind Siliguri for the headings too. */
        html[lang="bn"] .site .font-display { font-family: "Hind Siliguri", sans-serif; letter-spacing: 0; }
        html[lang="bn"] .site { line-height: 1.65; }
    </style>
@endpush

@section('body')
<div class="site min-h-screen">
    @php
        $links = [
            ['home', __('Home')],
            ['site.how', __('How it works')],
            ['site.why', __('Why SmartMMS')],
            ['site.support', __('Support')],
            ['site.faq', __('FAQ')],
        ];
        $locale = app()->getLocale();
        $user = auth()->user();
        $whatsappDigits = preg_replace('/\D+/', '', (string) config('smartmms.support_whatsapp'));
    @endphp

    <header class="sticky top-0 z-30 border-b border-slate-200 bg-white/95 backdrop-blur">
        <div class="mx-auto flex h-16 max-w-6xl items-center gap-4 px-4">
            <a href="{{ route('home') }}" class="flex items-center gap-2.5">
                <x-brand-mark class="h-9 w-9" />
                <span class="text-xl font-bold tracking-tight text-brand">{{ config('smartmms.company_name') }}</span>
            </a>

            <nav class="ml-6 hidden items-center gap-1 md:flex" aria-label="Main">
                @foreach ($links as [$name, $label])
                    <a href="{{ route($name) }}" class="rounded-lg px-3 py-2 text-base font-medium {{ request()->routeIs($name) ? 'bg-brand/10 text-brand' : 'text-slate-700 hover:bg-slate-100' }}">{{ $label }}</a>
                @endforeach
            </nav>

            {{-- Language switch: always visible, also on phones --}}
            <div class="ml-auto flex items-center rounded-full bg-slate-100 p-0.5 text-sm font-semibold md:order-last md:ml-2" role="group" aria-label="Language / ভাষা">
                <a href="{{ route('site.language', 'bn') }}" lang="bn" hreflang="bn"
                   class="bn rounded-full px-3 py-1.5 {{ $locale === 'bn' ? 'bg-brand text-white' : 'text-slate-600 hover:text-brand' }}" @if ($locale === 'bn') aria-current="true" @endif>বাংলা</a>
                <a href="{{ route('site.language', 'en') }}" lang="en" hreflang="en"
                   class="rounded-full px-3 py-1.5 {{ $locale === 'en' ? 'bg-brand text-white' : 'text-slate-600 hover:text-brand' }}" @if ($locale === 'en') aria-current="true" @endif>EN</a>
            </div>

            <div class="ml-auto hidden items-center gap-2 md:flex">
                @if ($user)
                    <x-btn :href="$user->homeUrl()" size="sm">{{ __('Go to my dashboard') }}</x-btn>
                @else
                    <a href="{{ route('login') }}" class="rounded-lg px-3 py-2 text-base font-semibold text-brand hover:bg-slate-100">{{ __('Log in') }}</a>
                    <x-btn :href="route('site.request')" size="sm">{{ __('Request account') }}</x-btn>
                @endif
            </div>

            <button type="button" id="publicMenuButton" class="rounded-lg p-2 text-2xl leading-none text-brand hover:bg-slate-100 md:hidden" aria-label="{{ __('Open menu') }}" aria-expanded="false" aria-controls="publicMenu">&#9776;</button>
        </div>

        <div id="publicMenu" class="hidden border-t border-slate-200 bg-white px-4 pb-4 md:hidden">
            <nav class="flex flex-col gap-1 pt-2" aria-label="Mobile">
                @foreach ($links as [$name, $label])
                    <a href="{{ route($name) }}" class="rounded-xl px-3 py-3 text-lg font-medium {{ request()->routeIs($name) ? 'bg-brand/10 text-brand' : 'text-slate-700' }}">{{ $label }}</a>
                @endforeach
            </nav>
            <div class="mt-3 flex flex-col gap-2">
                @if ($user)
                    <x-btn :href="$user->homeUrl()">{{ __('Go to my dashboard') }}</x-btn>
                @else
                    <x-btn :href="route('site.request')">{{ __('Request account') }}</x-btn>
                    <x-btn :href="route('login')" variant="secondary">{{ __('Log in') }}</x-btn>
                @endif
            </div>
        </div>
    </header>

    <main>
        @yield('content')
    </main>

    <footer class="mt-20 bg-brand text-white">
        <div class="mx-auto grid max-w-6xl gap-8 px-4 py-10 md:grid-cols-3">
            <div>
                <div class="flex items-center gap-2.5 text-xl font-bold"><x-brand-mark class="h-8 w-8 rounded-lg ring-1 ring-white/30" /> {{ config('smartmms.company_name') }}</div>
                <p class="mt-3 text-base text-white/80">{{ __("A medicine box for each person and one page for the family, so nobody has to remember everyone's tablets.") }}</p>
                @if ($locale === 'en')
                    <p class="bn mt-1 text-base text-white/60">পরিবারের সবার ওষুধ, এক জায়গায়।</p>
                @endif
            </div>

            <div>
                <div class="text-sm font-semibold uppercase tracking-wide text-white/60">{{ __('Talk to a person') }}</div>
                <ul class="mt-3 space-y-2 text-base">
                    <li class="flex items-center gap-2"><x-site-icon name="call" class="h-5 w-5 text-white/60" /><a class="hover:underline" href="tel:{{ preg_replace('/[^0-9+]/', '', (string) config('smartmms.support_phone')) }}">{{ config('smartmms.support_phone') }}</a></li>
                    <li class="flex items-center gap-2"><x-site-icon name="chat" class="h-5 w-5 text-white/60" /><a class="hover:underline" href="https://wa.me/{{ $whatsappDigits }}" rel="noopener">WhatsApp {{ config('smartmms.support_whatsapp') }}</a></li>
                    <li class="flex items-center gap-2"><x-site-icon name="mail" class="h-5 w-5 text-white/60" /><a class="hover:underline" href="mailto:{{ config('smartmms.support_email') }}">{{ config('smartmms.support_email') }}</a></li>
                    <li class="flex items-center gap-2 text-white/70"><x-site-icon name="clock" class="h-5 w-5 text-white/60" />{{ config('smartmms.support_hours') }}</li>
                </ul>
            </div>

            <div>
                <div class="text-sm font-semibold uppercase tracking-wide text-white/60">{{ __('Explore') }}</div>
                <ul class="mt-2 space-y-1 text-base">
                    @foreach ($links as [$name, $label])
                        <li><a class="hover:underline" href="{{ route($name) }}">{{ $label }}</a></li>
                    @endforeach
                    <li><a class="hover:underline" href="{{ route('site.request') }}">{{ __('Request an account') }}</a></li>
                    <li><a class="hover:underline" href="{{ route('login') }}">{{ __('Log in') }}</a></li>
                </ul>
            </div>
        </div>

        <div class="border-t border-white/15">
            <p class="mx-auto max-w-6xl px-4 py-4 text-sm text-white/70">
                {{ __(":name is a reminder and logging tool. It is not a medical device and does not give medical advice. Always follow your doctor's prescription.", ['name' => config('smartmms.company_name')]) }}
            </p>
        </div>
    </footer>
</div>
@endsection

@push('scripts')
    <script>
        (function () {
            var button = document.getElementById('publicMenuButton');
            var menu = document.getElementById('publicMenu');
            if (!button || !menu) { return; }
            button.addEventListener('click', function () {
                var open = menu.classList.toggle('hidden') === false;
                button.setAttribute('aria-expanded', open ? 'true' : 'false');
            });
        })();
    </script>
@endpush
