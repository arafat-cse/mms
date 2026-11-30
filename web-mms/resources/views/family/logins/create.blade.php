@extends('layouts.app')

@section('title', 'Add a login')
@section('header_sub', 'For a relative')

@section('content')
    <form method="POST" action="{{ route('logins.store') }}" class="mx-auto max-w-xl space-y-5 rounded-2xl bg-white p-5 shadow-sm ring-1 ring-slate-200" novalidate>
        @csrf

        <x-field label="Name" name="name" required autocomplete="off" />
        <x-field label="Email" name="email" type="email" required autocomplete="off" hint="They log in with this email." />
        <x-field label="Temporary password" name="password" :value="$suggestedPassword" class="font-mono"
                 hint="A password was made for you. You can type another one. They must choose their own at the first login." />

        <div>
            <label for="member_id" class="mb-1 block text-base font-semibold">Who can this login see?</label>
            <select id="member_id" name="member_id" class="w-full rounded-xl border border-slate-300 bg-white px-3 py-3 text-base">
                <option value="">The whole family (every member)</option>
                @foreach ($members as $member)
                    <option value="{{ $member->id }}" @selected((string) old('member_id') === (string) $member->id)>Only {{ $member->name }}</option>
                @endforeach
            </select>
            <p class="mt-1 text-sm text-slate-500">A login for one member sees and manages only that member: their medicines, times, box and history.</p>
            @error('member_id')<p class="mt-1 text-sm font-semibold text-red-700">{{ $message }}</p>@enderror
        </div>

        <div class="rounded-xl bg-sky-50 p-4 text-base text-sky-900">
            A relative can add medicines, change dose times and see the history. They cannot add logins, remove members or take a box away.
        </div>

        <div class="flex flex-wrap gap-3">
            <x-btn type="submit" class="!px-8 !py-4 !text-lg">Make the login</x-btn>
            <x-btn :href="route('logins.index')" variant="ghost" class="!py-4">Cancel</x-btn>
        </div>
    </form>
@endsection
