@extends('layouts.public')

@section('title', __('Questions and answers'))
@section('description', __('Answers to common questions: cost, Wi-Fi, power cuts, offline boxes, privacy and more.'))

@section('content')
    <section class="mx-auto max-w-6xl px-4 pb-4 pt-12 md:pt-16">
        <h1 class="font-display text-4xl font-bold leading-tight text-brand md:text-5xl">{{ __('Questions and answers') }}</h1>
        <p class="mt-4 text-xl text-slate-700">{{ __('Tap a question to read the answer.') }}</p>
    </section>

    <section class="mx-auto mt-6 max-w-6xl px-4">
        <div class="divide-y divide-slate-200 rounded-3xl bg-white ring-1 ring-slate-200">
            @foreach ([
                ['Who sets up my account?', __('We do. You send a request, our team calls you and opens your family account. You choose your own password the first time you log in.')],
                ['How much does it cost?', __('The price depends on how many boxes your family needs. Send a request or call us (:phone) and we will tell you before anything starts.', ['phone' => config('smartmms.support_phone')])],
                ['Do I need a computer?', __('No. A phone is enough to use the website. We set up the box and its Wi-Fi for you.')],
                ['Does every family member need a box?', __('Each person who takes medicine gets their own box, so the right box beeps for the right person. One family account manages all the boxes.')],
                ['What if the Wi-Fi at home stops working?', __('The box cannot talk to the website while the Wi-Fi is down, so your dashboard shows it as offline. When the Wi-Fi is back the box sends what it recorded. A dose that nobody confirmed shows as missed.')],
                ['What happens in a power cut?', __('The box needs power to run. While it is off it cannot remind anyone, and doses that came and went show as missed. When the power returns the box starts again and shows as online after a minute or two.')],
                ['My dashboard says a box is offline. What should I do?', __('Check that the box has power and that the home Wi-Fi works. Wait a couple of minutes. If it stays offline, call us and tell us the serial number.')],
                ['The time on the box looks wrong.', __('The box sets its clock from the internet. Check the Wi-Fi. If it is still wrong after a few minutes, call us.')],
                ['I lost the setup sheet or the device token.', __('The token cannot be shown again for safety. Call us and we make a new token and print a new sheet. The old token stops working.')],
                ['Can my brother or sister also use the website?', __('Yes. The family owner can create extra logins for relatives. They can add medicines and see the history, but cannot create logins or delete members.')],
                ['Who can see our medicines?', __('Only your family. Our company staff can see whether a box is online and how many doses were taken, but never which medicines or glucose readings.')],
                ['Can SmartMMS tell me how much insulin to take?', __('No. SmartMMS is a reminder and logging tool. It never calculates or recommends doses and it is not a medical device. Always follow your doctor\'s prescription.')],
                ['Can I stop using SmartMMS?', __('Yes, at any time. Call us and we switch the account off.')],
            ] as [$question, $answer])
                <details class="group p-6">
                    <summary class="flex cursor-pointer list-none items-center justify-between gap-4 text-lg font-semibold text-brand">
                        <span>{{ __($question) }}</span>
                        <span class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-slate-100 text-xl leading-none transition group-open:rotate-45" aria-hidden="true">+</span>
                    </summary>
                    <p class="mt-3 text-lg leading-relaxed text-slate-700">{{ $answer }}</p>
                </details>
            @endforeach
        </div>
    </section>

    <section class="mx-auto mt-8 max-w-6xl px-4">
        <p class="text-lg text-slate-700">{{ __('Did not find your answer?') }} <a href="{{ route('site.support') }}" class="font-semibold text-brand-light hover:underline">{{ __('Talk to our support team') }}</a>.</p>
    </section>

    @include('site.partials.cta')
@endsection
