@extends('layouts.public')

@section('title', __('How SmartMMS works'))
@section('description', __('From your first request to the first dose: how SmartMMS works step by step, with the box buttons and lights explained.'))

@section('content')
    <section class="mx-auto max-w-6xl px-4 pb-6 pt-12 md:pt-16">
        @if (app()->getLocale() === 'en')
            <p class="bn text-lg font-medium text-brand-light">কীভাবে কাজ করে</p>
        @endif
        <h1 class="font-display mt-2 max-w-3xl text-4xl font-bold leading-tight text-brand md:text-5xl">{{ __('How SmartMMS works') }}</h1>
        <p class="mt-4 max-w-2xl text-xl leading-relaxed text-slate-700">
            {{ __('You fill in one short form. We do the setup. After that, the only thing anyone at home does is press one button.') }}
        </p>
    </section>

    @php
        $stages = [
            ['Before the box arrives', [
                ['form', 'Ask for an account', 'Fill in the short request form. It takes a minute and you do not choose a password yet.'],
                ['call', 'We set everything up', 'Our team calls you, opens your family account and prepares one box for each person who takes medicine. Each box comes with a printed setup sheet, or we walk you through it on the phone.'],
                ['wifi', 'We set up the Wi-Fi for you', 'Tell us your home Wi-Fi name and password. We put them into your account and the boxes join by themselves. Nothing to set up on the box.'],
            ]],
            ['At home', [
                ['plug', 'Plug in at home', 'Power the box on. Within a minute or two it shows as Online on your family page. If your Wi-Fi password ever changes, call us and we update it. Only our team can see it.'],
                ['phone', 'Add medicines from your phone', 'Log in and press “+ Add medicine”: the person, the medicine, the compartment, the times and the days. Before saving you see a plain sentence such as “Rahim\'s box will beep at 08:00 and 20:00 and light compartment 2.” The box picks up the change by itself.'],
            ]],
            ['Every day', [
                ['light', 'The box beeps and lights the compartment', 'At dose time the person\'s own box beeps and the light of the compartment holding that medicine comes on. Two medicines due together light both compartments.'],
                ['check', 'Press Confirm, the family sees it', 'They take the medicine and press Confirm. Your family page shows it as taken. If nobody confirms, it is marked “Missed” and you get an alert, so you can call.'],
            ]],
        ];
        $n = 0;
    @endphp

    <section class="mx-auto max-w-6xl px-4">
        <div class="space-y-12">
            @foreach ($stages as [$stage, $steps])
                <div class="grid gap-6 md:grid-cols-[14rem_1fr]">
                    <h2 class="font-display text-2xl font-bold text-slate-400 md:pt-3">{{ __($stage) }}</h2>
                    <ol class="divide-y divide-slate-200 rounded-3xl bg-white ring-1 ring-slate-200">
                        @foreach ($steps as [$icon, $title, $text])
                            @php $n++; @endphp
                            <li class="flex gap-5 p-6 md:p-7">
                                <div class="flex shrink-0 flex-col items-center">
                                    <span class="font-display text-3xl font-bold tabular-nums text-brand">{{ \App\Support\SiteText::n($n) }}</span>
                                </div>
                                <div>
                                    <h3 class="flex items-center gap-2 text-xl font-semibold text-slate-900">
                                        <x-site-icon :name="$icon" class="h-6 w-6 text-brand-light" /> {{ __($title) }}
                                    </h3>
                                    <p class="mt-2 text-lg leading-relaxed text-slate-700">{{ __($text) }}</p>
                                </div>
                            </li>
                        @endforeach
                    </ol>
                </div>
            @endforeach
        </div>
    </section>

    {{-- The box itself --}}
    <section class="mx-auto mt-16 max-w-6xl px-4">
        <div class="grid items-start gap-10 rounded-3xl bg-white p-7 ring-1 ring-slate-200 md:grid-cols-[1fr_1.1fr] md:p-10">
            <div>
                <h2 class="font-display text-3xl font-bold text-brand">{{ __('The box, up close') }}</h2>
                <p class="mt-2 text-lg text-slate-600">{{ __('The usual box has four compartments: morning, noon, evening and night. One light under each, and two buttons.') }}</p>
                <x-site-box class="mt-6" />
            </div>

            <div class="space-y-8">
                <div>
                    <h3 class="text-xl font-semibold text-slate-900">{{ __('The two buttons') }}</h3>
                    <dl class="mt-3 space-y-3 text-lg">
                        <div class="flex gap-3"><dt class="w-28 shrink-0 font-semibold text-green-700">{{ __('Confirm') }}</dt><dd class="text-slate-700">{{ __('“I took my medicine.” Confirms every compartment that is lit.') }}</dd></div>
                        <div class="flex gap-3"><dt class="w-28 shrink-0 font-semibold text-slate-700">{{ __('Snooze') }}</dt><dd class="text-slate-700">{{ __('“Remind me again in a few minutes.”') }}</dd></div>
                        <div class="flex gap-3"><dt class="w-28 shrink-0 font-semibold text-slate-700">{{ __('Hold both for 15 seconds') }}</dt><dd class="text-slate-700">{{ __('Factory reset. The box forgets its Wi-Fi and settings, so please ask us first.') }}</dd></div>
                    </dl>
                </div>

                <div>
                    <h3 class="text-xl font-semibold text-slate-900">{{ __('What the lights mean') }}</h3>
                    <ul class="mt-3 space-y-3 text-lg text-slate-700">
                        <li class="flex items-start gap-3"><span class="mt-1.5 h-4 w-4 shrink-0 rounded-full bg-yellow-400 ring-4 ring-yellow-100"></span><span>{!! __('A compartment light is on: <strong>take the medicine from that compartment</strong>. Steady is a normal reminder.') !!}</span></li>
                        <li class="flex items-start gap-3"><span class="mt-1.5 h-4 w-4 shrink-0 animate-pulse rounded-full bg-yellow-400"></span><span>{{ __('Yellow blinking fast: insulin. Slow blink: snoozed.') }}</span></li>
                        <li class="flex items-start gap-3"><span class="mt-1.5 h-4 w-4 shrink-0 rounded-full bg-green-500"></span><span>{{ __('Green: confirmed, well done.') }}</span></li>
                        <li class="flex items-start gap-3"><span class="mt-1.5 h-4 w-4 shrink-0 rounded-full bg-red-500"></span><span>{{ __('Red: a dose was missed.') }}</span></li>
                        <li class="flex items-start gap-3"><span class="mt-1.5 h-4 w-4 shrink-0 animate-pulse rounded-full bg-red-500"></span><span>{{ __('Red double blink: the storage temperature is out of range.') }}</span></li>
                    </ul>
                </div>
            </div>
        </div>
    </section>

    <section class="mx-auto mt-10 max-w-6xl px-4">
        <div class="flex gap-4 rounded-2xl border border-amber-300 bg-amber-50 p-6">
            <x-site-icon name="shield" class="h-7 w-7 shrink-0 text-amber-700" />
            <div>
                <h2 class="text-xl font-semibold text-amber-900">{{ __('What SmartMMS does not do') }}</h2>
                <p class="mt-1 text-lg text-amber-900">
                    {{ __('SmartMMS is a reminder and logging tool. It does not calculate or recommend insulin doses, it does not diagnose, and it is not a medical device. You enter the doses your doctor prescribed, and SmartMMS reminds you.') }}
                </p>
            </div>
        </div>
    </section>

    @include('site.partials.cta')
@endsection
