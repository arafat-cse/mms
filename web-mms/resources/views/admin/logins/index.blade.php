@extends('layouts.admin')

@section('title', 'Company logins')
@section('header_sub', 'Super admin and admins')

@section('content')
    @include('partials.credentials-card')

    <div class="mb-5 flex flex-wrap items-center justify-between gap-3">
        <p class="max-w-xl text-base text-slate-600">
            An admin can look at everything and create families, boxes and handle account requests, but cannot edit or delete anything.
            Super admin logins are managed with <code class="rounded bg-slate-100 px-1">php artisan smartmms:create-admin</code>.
        </p>
        <x-btn :href="route('admin.logins.create')">+ Add an admin</x-btn>
    </div>

    <div class="space-y-3">
        @foreach ($logins as $login)
            <article class="rounded-2xl bg-white p-4 shadow-sm ring-1 ring-slate-200 {{ $login->active ? '' : 'opacity-75' }}">
                <div class="flex flex-wrap items-start justify-between gap-3">
                    <div>
                        <h2 class="text-lg font-bold leading-tight">{{ $login->name }}</h2>
                        <div class="break-all text-sm text-slate-500">{{ $login->email }}</div>
                    </div>
                    <div class="flex flex-wrap gap-1.5">
                        @if ($login->isSuperAdmin())
                            <x-chip tone="brand">Super admin</x-chip>
                        @else
                            <x-chip tone="gray">Admin</x-chip>
                        @endif
                        @if ($login->is(auth()->user()))<x-chip tone="gray">You</x-chip>@endif
                        @unless ($login->active)<x-chip tone="red">Switched off</x-chip>@endunless
                        @if ($login->must_change_password)<x-chip tone="amber">Has not chosen a password yet</x-chip>@endif
                    </div>
                </div>

                @if ($login->isAdmin())
                    <div class="mt-3 flex flex-wrap gap-2">
                        <form method="POST" action="{{ route('admin.logins.reset', $login) }}"
                              onsubmit="return confirm('Make a new temporary password for {{ e($login->name) }}? Their old password stops working and they are logged out.')">
                            @csrf
                            <x-btn type="submit" variant="warning" size="sm">New temporary password</x-btn>
                        </form>

                        <form method="POST" action="{{ route('admin.logins.toggle', $login) }}"
                              onsubmit="return confirm('{{ $login->active ? 'Switch off '.e($login->name).'? They are logged out at once and cannot log in.' : 'Let '.e($login->name).' log in again?' }}')">
                            @csrf
                            @method('PATCH')
                            <x-btn type="submit" :variant="$login->active ? 'danger' : 'success'" size="sm">{{ $login->active ? 'Switch off' : 'Switch on' }}</x-btn>
                        </form>
                    </div>
                @endif
            </article>
        @endforeach
    </div>
@endsection
