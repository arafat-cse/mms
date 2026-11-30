@extends('layouts.public')

@section('title', __('Why a family needs SmartMMS'))
@section('description', __('Forgotten doses, double doses, parents living alone, children and insulin timing: why families use SmartMMS.'))

@section('content')
    <section class="mx-auto max-w-6xl px-4 pb-4 pt-12 md:pt-16">
        @if (app()->getLocale() === 'en')
            <p class="bn text-lg font-medium text-brand-light">কেন দরকার</p>
        @endif
        <h1 class="font-display mt-2 max-w-3xl text-4xl font-bold leading-tight text-brand md:text-5xl">{{ __('Why a family needs SmartMMS') }}</h1>
        <p class="mt-4 max-w-2xl text-xl leading-relaxed text-slate-700">
            {{ __('One person with one tablet is easy. Three people with six medicines between them, at different times, is where things slip.') }}
        </p>
    </section>

    {{-- The situations, written as they happen --}}
    <section class="mx-auto mt-8 max-w-6xl px-4">
        <div class="grid gap-x-12 md:grid-cols-2">
            @foreach ([
                ['pill', 'Forgotten doses, and doses taken twice', 'A guest arrives, the day goes differently, and the 2 pm tablet is forgotten. Or taken twice, “just in case”. The light shows what is due now, and Confirm turns it off, so a second dose from the same compartment does not look due.'],
                ['family', 'Parents who live alone or far away', 'You can see from your own phone whether Amma took her morning tablet, without calling her every day to ask. If a dose is missed, you know within the hour and can call.'],
                ['check', 'Children and teenagers', 'Children should not manage medicine alone, and parents cannot always be there. The child presses Confirm; the parent sees it at work.'],
                ['list', 'Many medicines, many people', 'Grandmother\'s blood pressure tablets, Abba\'s diabetes medicine, a child\'s vitamin. One family page keeps every person, medicine, compartment and time in one place.'],
                ['drop', 'Diabetes and insulin timing', 'Insulin before a meal, a tablet after it, a long-acting dose at night. SmartMMS keeps insulin and tablets apart, logs glucose readings with a simple chart, and watches the insulin storage temperature.'],
                ['thermo', 'Medicine stored the right way', 'Insulin and some other medicines must stay within a temperature range. With the sensor fitted, the box measures it and warns you with a red light and an alert.'],
                ['chart', 'A clear record for the doctor', 'Instead of “I think she took them most days”, show the doctor the history of what was taken and missed, by person and date, or download it as a spreadsheet.'],
            ] as $i => [$icon, $title, $text])
                <article class="flex gap-5 border-t border-slate-200 py-8">
                    <span class="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-white text-brand-light ring-1 ring-slate-200">
                        <x-site-icon :name="$icon" class="h-6 w-6" />
                    </span>
                    <div>
                        <h2 class="text-xl font-semibold text-slate-900">{{ __($title) }}</h2>
                        <p class="mt-2 text-lg leading-relaxed text-slate-700">{{ __($text) }}</p>
                    </div>
                </article>
            @endforeach
        </div>
    </section>

    {{-- Privacy stands apart: it is a promise, not a feature --}}
    <section class="mx-auto mt-6 max-w-6xl px-4">
        <div class="grid gap-6 rounded-3xl bg-brand p-8 text-white md:grid-cols-[auto_1fr] md:p-10">
            <span class="flex h-14 w-14 items-center justify-center rounded-2xl bg-white/10">
                <x-site-icon name="shield" class="h-8 w-8" />
            </span>
            <div>
                <h2 class="font-display text-2xl font-bold md:text-3xl">{{ __('Your family\'s medicines stay with your family') }}</h2>
                <p class="mt-3 max-w-3xl text-lg leading-relaxed text-white/85">
                    {{ __('Only the logins of your family see which medicines anyone takes. Our staff can see whether a box is online and how many doses were taken or missed, so we can help when something is wrong, but never the names of the medicines.') }}
                </p>
            </div>
        </div>

        <p class="mt-6 rounded-2xl border border-amber-300 bg-amber-50 p-5 text-lg text-amber-900">
            <strong>{{ __('Please note:') }}</strong> {{ __('SmartMMS is a reminder and logging tool. It is not a medical device and does not replace medical advice. Always follow your doctor\'s prescription.') }}
        </p>
    </section>

    @include('site.partials.cta')
@endsection
