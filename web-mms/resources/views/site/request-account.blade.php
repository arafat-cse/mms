@extends('layouts.public')

@section('title', __('Request an account'))
@section('description', __('Ask for a SmartMMS family account. Our team will call you and set everything up.'))

@section('content')
    <section class="mx-auto max-w-2xl px-4 pb-6 pt-12 md:pt-16">
        <h1 class="font-display text-4xl font-bold leading-tight text-brand">{{ __('Request an account') }}</h1>
        <p class="mt-3 text-xl leading-relaxed text-slate-700">{{ __('Tell us a little about your family. We will call you, set everything up and send you the boxes. No password and no payment now.') }}</p>
    </section>

    <section class="mx-auto max-w-2xl px-4">
        <form method="POST" action="{{ route('site.request.store') }}" class="space-y-5 rounded-3xl bg-white p-6 ring-1 ring-slate-200 md:p-8" novalidate>
            @csrf

            @if ($errors->any())
                <div class="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-base font-medium text-red-800" role="alert">
                    {{ __('Please check the red messages below.') }}
                </div>
            @endif

            {{-- Honeypot: people never see this field, spam bots fill it in. --}}
            <div class="hidden" aria-hidden="true">
                <label for="company_url">Leave this empty</label>
                <input id="company_url" name="company_url" type="text" tabindex="-1" autocomplete="off" value="">
            </div>

            <x-field :label="__('Family name')" name="family_name" required :placeholder="__('for example Rahman Family')" autocomplete="family-name" />
            <x-field :label="__('Your name')" name="contact_name" required autocomplete="name" />
            <x-field :label="__('Your email')" name="email" type="email" required autocomplete="email" />
            <x-field :label="__('Your phone number')" name="phone" type="tel" required autocomplete="tel" :hint="__('We will call you on this number.')" />
            <x-field :label="__('Address')" name="address" autocomplete="street-address" :hint="__('Optional. Helps us plan delivery.')" />
            <x-field :label="__('How many people need a box?')" name="member_count" type="number" min="1" max="20" inputmode="numeric" :hint="__('Optional. One box for each person who takes medicine.')" />
            <x-field :label="__('Anything else we should know?')" name="message" as="textarea" rows="4" :hint="__('Optional. For example: a family member has diabetes.')" />

            <x-btn type="submit" class="w-full !py-4 !text-lg">{{ __('Send my request') }}</x-btn>

            <p class="text-center text-sm text-slate-500">
                {{ __('Already have a login?') }} <a href="{{ route('login') }}" class="font-semibold text-brand-light hover:underline">{{ __('Log in') }}</a>.
                {{ __('We only use your details to contact you about SmartMMS.') }}
            </p>
        </form>
    </section>
@endsection
