@extends('layouts.public')

@section('title', __('Never miss a dose'))
@section('description', __('SmartMMS: a medicine box for each person in the family and one page on your phone. The box beeps and lights the right compartment; you see who took their medicine.'))

@section('content')
    {{-- Hero --}}
    <section class="overflow-hidden">
        <div class="mx-auto grid max-w-6xl items-center gap-12 px-4 pb-14 pt-10 md:grid-cols-[1.05fr_1fr] md:pb-20 md:pt-16">
            <div>
                @if (app()->getLocale() === 'en')
                    <p class="bn text-lg font-medium text-brand-light">পরিবারের সবার ওষুধ, এক জায়গায়</p>
                @endif
                <h1 class="font-display mt-3 text-4xl font-bold leading-[1.1] text-brand md:text-[3.4rem]">
                    {{ __('Never miss a dose. Even when you are not at home.') }}
                </h1>
                <p class="mt-5 max-w-xl text-xl leading-relaxed text-slate-700">
                    {{ __('Each person gets their own medicine box. At the right time it beeps and lights the compartment to take from. On your phone you see who took their medicine, and who did not.') }}
                </p>

                <div class="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center">
                    <x-btn :href="route('site.request')" class="!px-7 !py-4 !text-lg">{{ __('Request an account') }}</x-btn>
                    <a href="{{ route('site.how') }}" class="inline-flex items-center gap-2 px-2 py-3 text-lg font-semibold text-brand hover:underline">
                        {{ __('How it works') }} <x-site-icon name="arrow" class="h-5 w-5" />
                    </a>
                </div>
                <p class="mt-3 text-base text-slate-500">{{ __('Already a customer?') }} <a href="{{ route('login') }}" class="font-semibold text-brand-light hover:underline">{{ __('Log in') }}</a></p>

                <ul class="mt-9 grid gap-3 text-base text-slate-700 sm:grid-cols-3 sm:gap-4">
                    <li class="flex gap-2"><x-site-icon name="light" class="mt-0.5 h-5 w-5 shrink-0 text-amber-500" />{{ __('One light per compartment') }}</li>
                    <li class="flex gap-2"><x-site-icon name="offline" class="mt-0.5 h-5 w-5 shrink-0 text-brand-light" />{{ __('Still reminds if the internet drops') }}</li>
                    <li class="flex gap-2"><x-site-icon name="wrench" class="mt-0.5 h-5 w-5 shrink-0 text-brand-light" />{{ __('We set it up for you') }}</li>
                </ul>
            </div>

            {{-- The box, with what the family sees on the phone --}}
            <div class="relative mx-auto w-full max-w-md md:max-w-none">
                <div class="absolute -right-24 -top-16 h-72 w-72 rounded-full bg-amber-100/70 blur-2xl" aria-hidden="true"></div>
                <div class="relative">
                    <x-site-box />
                </div>

                <div class="relative -mt-6 ml-auto w-[85%] max-w-xs rounded-2xl bg-white p-4 shadow-xl ring-1 ring-slate-200 sm:-mt-10" aria-hidden="true">
                    <div class="flex items-center gap-2 text-xs font-semibold uppercase tracking-wide text-slate-400">
                        <x-brand-mark class="h-5 w-5" /> SmartMMS · {{ __('now') }}
                    </div>
                    <div class="mt-2 flex items-start gap-3">
                        <span class="mt-1 h-2.5 w-2.5 shrink-0 rounded-full bg-pink-500"></span>
                        <p class="text-base leading-snug text-slate-800">{!! __('<strong>Amma</strong> took Losartan 50 mg at :time', ['time' => \App\Support\SiteText::n('08:02')]) !!} <span class="text-green-600">✓</span></p>
                    </div>
                    <div class="mt-2 flex items-start gap-3 border-t border-slate-100 pt-2">
                        <span class="mt-1 h-2.5 w-2.5 shrink-0 rounded-full bg-sky-600"></span>
                        <p class="text-base leading-snug text-slate-500">{{ __('Abba · insulin at :time, waiting', ['time' => \App\Support\SiteText::n('13:00')]) }}</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    {{-- One day with the box --}}
    <section class="border-y border-slate-200 bg-white">
        <div class="mx-auto max-w-6xl px-4 py-14 md:py-16">
            <div class="max-w-2xl">
                <h2 class="font-display text-3xl font-bold text-brand md:text-4xl">{{ __('One ordinary day') }}</h2>
                <p class="mt-3 text-lg text-slate-600">{{ __("This is what actually happens, for Amma's morning tablet and Abba's evening one.") }}</p>
            </div>

            <ol class="relative mt-10 grid gap-8 md:grid-cols-4 md:gap-6">
                <li class="absolute left-[1.15rem] top-[1.1rem] hidden h-px w-[calc(100%-2.5rem)] bg-slate-200 md:block" aria-hidden="true" role="presentation"></li>
                @foreach ([
                    ['08:00', 'bell', 'bg-amber-100 text-amber-700', 'The box speaks up', 'It beeps and the light under সকাল (morning) comes on. Amma knows which compartment without reading anything.'],
                    ['08:02', 'check', 'bg-green-100 text-green-700', 'One press', 'She takes the tablet and presses Confirm. The light goes out and turns green for a moment.'],
                    ['08:03', 'phone', 'bg-sky-100 text-sky-700', 'You see it', 'In Dhaka, Chattogram or abroad, your phone shows “Taken at 08:02”. No phone call needed.'],
                    ['20:30', 'alert', 'bg-red-100 text-red-700', 'If nobody confirms', 'Abba\'s 20:00 dose stays open, so it is marked missed and you get an alert. Now you know to call him.'],
                ] as [$time, $icon, $tone, $title, $text])
                    <li class="relative flex gap-4 md:block">
                        <span class="relative z-10 flex h-9 w-9 shrink-0 items-center justify-center rounded-full {{ $tone }} ring-4 ring-white">
                            <x-site-icon :name="$icon" class="h-5 w-5" />
                        </span>
                        <div class="md:mt-4">
                            <div class="font-display text-2xl font-bold tabular-nums text-brand">{{ \App\Support\SiteText::n($time) }}</div>
                            <h3 class="mt-1 text-lg font-semibold text-slate-900">{{ __($title) }}</h3>
                            <p class="mt-1 text-base leading-relaxed text-slate-600">{{ __($text) }}</p>
                        </div>
                    </li>
                @endforeach
            </ol>
        </div>
    </section>

    {{-- What is included --}}
    <section class="mx-auto max-w-6xl px-4 pt-16">
        <div class="grid gap-10 md:grid-cols-[0.9fr_1.1fr]">
            <div>
                <h2 class="font-display text-3xl font-bold text-brand md:text-4xl">{{ __('What you get') }}</h2>
                <p class="mt-3 text-lg leading-relaxed text-slate-600">
                    {{ __('Boxes for the people who take medicine, and one family page for everyone who looks after them. You add the medicines from your phone; nobody has to program the box.') }}
                </p>
                <a href="{{ route('site.why') }}" class="mt-5 inline-flex items-center gap-2 text-lg font-semibold text-brand hover:underline">
                    {{ __('Why families use it') }} <x-site-icon name="arrow" class="h-5 w-5" />
                </a>
            </div>

            <dl class="grid gap-x-8 gap-y-7 sm:grid-cols-2">
                @foreach ([
                    ['family', 'Every person, their own box', 'Each family member has a box and a colour, so the family page never mixes up whose medicine is whose.'],
                    ['light', 'The right compartment lights', 'Two medicines due together? Both lights come on. One press on Confirm covers both.'],
                    ['alert', 'Alerts that mean something', 'A missed dose, a box that went offline, insulin stored too warm. Not a stream of notifications.'],
                    ['drop', 'Diabetes, taken seriously', 'Insulin kept apart from tablets, a glucose log with a chart, and a storage temperature check.'],
                    ['list', 'History for the doctor', 'Who took what and when, filtered by person and date, ready to download as a spreadsheet.'],
                    ['call', 'People you can phone', 'We set the boxes up, answer the phone, and reset or replace a box when something goes wrong.'],
                ] as [$icon, $title, $text])
                    <div class="flex gap-4">
                        <x-site-icon :name="$icon" class="mt-0.5 h-7 w-7 shrink-0 text-brand-light" />
                        <div>
                            <dt class="text-lg font-semibold text-slate-900">{{ __($title) }}</dt>
                            <dd class="mt-1 text-base leading-relaxed text-slate-600">{{ __($text) }}</dd>
                        </div>
                    </div>
                @endforeach
            </dl>
        </div>
    </section>

    {{-- A person on the phone --}}
    <section class="mx-auto mt-16 max-w-6xl px-4">
        <div class="grid items-center gap-6 rounded-3xl bg-white p-7 ring-1 ring-slate-200 md:grid-cols-[auto_1fr_auto] md:p-9">
            <span class="flex h-14 w-14 items-center justify-center rounded-2xl bg-brand/5 text-brand">
                <x-site-icon name="call" class="h-7 w-7" />
            </span>
            <div>
                <h2 class="text-2xl font-semibold text-brand">{{ __('Rather talk it through first?') }}</h2>
                <p class="mt-1 text-lg text-slate-700">
                    {{ __('Call') }} <a class="font-semibold text-brand hover:underline" href="tel:{{ preg_replace('/[^0-9+]/', '', (string) config('smartmms.support_phone')) }}">{{ config('smartmms.support_phone') }}</a>
                    {{ __('and a person answers.') }} {{ config('smartmms.support_hours') }}.
                </p>
            </div>
            <x-btn :href="route('site.support')" variant="secondary">{{ __('How we support you') }}</x-btn>
        </div>
    </section>

    @include('site.partials.cta')
@endsection
