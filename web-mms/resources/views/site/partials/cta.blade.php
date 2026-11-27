{{-- Call to action at the bottom of public pages. --}}
<section class="mx-auto mt-16 max-w-6xl px-4">
    <div class="relative overflow-hidden rounded-3xl bg-brand px-7 py-10 text-white md:px-12 md:py-12">
        <div class="absolute -right-10 -top-10 h-48 w-48 rounded-full bg-amber-300/20" aria-hidden="true"></div>
        <div class="relative grid items-center gap-8 md:grid-cols-[1fr_auto]">
            <div>
                <h2 class="font-display text-3xl font-bold leading-tight">{{ __('Tell us who takes medicine. We do the rest.') }}</h2>
                <p class="mt-3 max-w-2xl text-lg text-white/85">
                    {{ __('Send a short request: no password, no payment. We call you, set up the account and the Wi-Fi, and bring the boxes.') }}
                </p>
            </div>
            <div class="flex flex-col gap-3 sm:flex-row md:flex-col">
                <a href="{{ route('site.request') }}" class="rounded-xl bg-white px-7 py-4 text-center text-lg font-semibold text-brand shadow hover:bg-slate-100">{{ __('Request an account') }}</a>
                <a href="{{ route('site.support') }}" class="rounded-xl px-7 py-3 text-center text-lg font-semibold text-white ring-1 ring-white/50 hover:bg-white/10">{{ __('Talk to us first') }}</a>
            </div>
        </div>
    </div>
</section>
