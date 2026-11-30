@extends('layouts.admin')

@section('title', 'Add an admin')
@section('header_sub', 'Company login')

@section('content')
    <form method="POST" action="{{ route('admin.logins.store') }}" class="mx-auto max-w-xl space-y-5 rounded-2xl bg-white p-5 shadow-sm ring-1 ring-slate-200" novalidate>
        @csrf

        <x-field label="Name" name="name" required autocomplete="off" />
        <x-field label="Email" name="email" type="email" required autocomplete="off" hint="They log in at the company login page with this email." />
        <x-field label="Temporary password" name="password" :value="$suggestedPassword" class="font-mono"
                 hint="A password was made for you. You can type another one. They must choose their own at the first login." />

        <div class="rounded-xl bg-sky-50 p-4 text-base text-sky-900">
            An admin can look at every family and box, open a family's pages read-only, create families and boxes and handle account requests. They cannot edit, delete, switch off or reset anything.
        </div>

        <div class="flex flex-wrap gap-3">
            <x-btn type="submit" class="!px-8 !py-4 !text-lg">Make the login</x-btn>
            <x-btn :href="route('admin.logins.index')" variant="ghost" class="!py-4">Cancel</x-btn>
        </div>
    </form>
@endsection
