@extends('layouts.public')

@section('title', __('Human support'))
@section('description', __('Real people set up your SmartMMS account and boxes and help you by phone, WhatsApp and email.'))

@section('content')
    @php
        $whatsappDigits = preg_replace('/\D+/', '', (string) config('smartmms.support_whatsapp'));
        $phoneLink = preg_replace('/[^0-9+]/', '', (string) config('smartmms.support_phone'));
    @endphp

    <section class="mx-auto max-w-6xl px-4 pb-4 pt-12 md:pt-16">
        <h1 class="font-display max-w-3xl text-4xl font-bold leading-tight text-brand md:text-5xl">{{ __('Real people, real help') }}</h1>
        <p class="mt-4 max-w-2xl text-xl leading-relaxed text-slate-700">{{ __('You do not have to work out technology on your own. We set it up and we stay with you.') }}</p>
    </section>

    <section class="mx-auto mt-6 max-w-6xl px-4">
        <div class="grid gap-4 md:grid-cols-3">
            @foreach ([
                ['call', __('Call us'), config('smartmms.support_phone'), 'tel:'.$phoneLink],
                ['chat', 'WhatsApp', config('smartmms.support_whatsapp'), 'https://wa.me/'.$whatsappDigits],
                ['mail', __('Email'), config('smartmms.support_email'), 'mailto:'.config('smartmms.support_email')],
            ] as [$icon, $label, $value, $href])
                <a href="{{ $href }}" @if (str_starts_with($href, 'https')) rel="noopener" @endif
                   class="flex items-center gap-4 rounded-2xl bg-white p-6 ring-1 ring-slate-200 transition hover:ring-brand-light">
                    <span class="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-brand/5 text-brand">
                        <x-site-icon :name="$icon" class="h-6 w-6" />
                    </span>
                    <span>
                        <span class="block text-lg font-semibold text-brand">{{ $label }}</span>
                        <span class="block break-all text-lg text-slate-700">{{ $value }}</span>
                    </span>
                </a>
            @endforeach
        </div>
        <p class="mt-4 flex items-center gap-2 text-lg text-slate-600"><x-site-icon name="clock" class="h-5 w-5" /> {{ config('smartmms.support_hours') }}</p>
    </section>

    <section class="mx-auto mt-12 max-w-6xl px-4">
        <div class="grid gap-8 md:grid-cols-[14rem_1fr]">
            <h2 class="font-display text-2xl font-bold text-slate-400 md:pt-3">{{ __('How we help you') }}</h2>
            <ul class="divide-y divide-slate-200 rounded-3xl bg-white ring-1 ring-slate-200">
                @foreach ([
                    ['We open your account', 'You never create an account yourself. After your request, our team calls you, checks the details and opens your family account.'],
                    ['We prepare your boxes', 'We choose the number of compartments, register each box to your family and print a setup sheet with the website address and the device token.'],
                    ['A setup call if you want one', 'We can stay on the phone while your first box comes online at home.'],
                    ['Lost password? We reset it', 'If someone forgets the password, call us. We make a temporary password and you choose a new one at the next login.'],
                    ['A box that does not connect', 'We check whether it is online, help with the Wi-Fi, reset it or replace it. A new box gets a new token, and the old one stops working.'],
                    ['Changes in your family', 'A new baby, a grandparent moving in: we add boxes and logins. You can add relatives\' logins yourself from the dashboard.'],
                ] as [$title, $text])
                    <li class="p-6">
                        <h3 class="text-xl font-semibold text-slate-900">{{ __($title) }}</h3>
                        <p class="mt-1 text-lg leading-relaxed text-slate-700">{{ __($text) }}</p>
                    </li>
                @endforeach
            </ul>
        </div>
    </section>

    <section class="mx-auto mt-12 grid max-w-6xl gap-6 px-4 md:grid-cols-2">
        <div class="rounded-3xl bg-white p-7 ring-1 ring-slate-200">
            <h2 class="text-xl font-semibold text-brand">{{ __('Please have ready when you call') }}</h2>
            <ul class="mt-3 space-y-2 text-lg text-slate-700">
                @foreach ([
                    'Your family name',
                    'The serial number of the box (for example SMMS-0001), printed on the setup sheet',
                    'What the box lights are doing, if you can see them',
                ] as $item)
                    <li class="flex gap-2"><x-site-icon name="check" class="mt-1 h-5 w-5 shrink-0 text-green-600" />{{ __($item) }}</li>
                @endforeach
            </ul>
        </div>

        <div class="rounded-3xl bg-white p-7 ring-1 ring-slate-200">
            <h2 class="text-xl font-semibold text-brand">{{ __('How fast do we answer?') }}</h2>
            <p class="mt-3 text-lg leading-relaxed text-slate-700">
                {{ __('We answer calls during our opening hours. Requests and emails get an answer within one working day. A medicine reminder that stops working is always our first priority.') }}
            </p>
        </div>
    </section>

    <section class="mx-auto mt-6 max-w-6xl px-4">
        <div class="flex gap-4 rounded-3xl border border-green-300 bg-green-50 p-7">
            <x-site-icon name="shield" class="h-7 w-7 shrink-0 text-green-800" />
            <div>
                <h2 class="text-xl font-semibold text-green-900">{{ __('Your privacy') }}</h2>
                <p class="mt-1 text-lg text-green-900">
                    {{ __('Our staff can see whether your box is online and how many doses were taken or missed. They cannot see which medicines you take, your glucose readings or your family\'s names on the boxes.') }}
                </p>
            </div>
        </div>
    </section>

    @include('site.partials.cta')
@endsection
