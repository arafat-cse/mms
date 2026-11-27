{{-- Line icons for the public site (one drawing style, 24x24, stroke). Usage: <x-site-icon name="bell" class="h-6 w-6" /> --}}
@props(['name'])

@php
    $paths = [
        'box' => '<rect x="3" y="7" width="18" height="12" rx="2.5"/><path d="M3 11h18M8 7v4M13 7v4M18 7v4"/><path d="M6 4h12"/>',
        'light' => '<path d="M9 18h6M10 21h4"/><path d="M12 3a6 6 0 0 0-3.6 10.8c.6.5 1 1.2 1 2V16h5.2v-.2c0-.8.4-1.5 1-2A6 6 0 0 0 12 3z"/>',
        'bell' => '<path d="M6 16V11a6 6 0 1 1 12 0v5l1.5 2h-15L6 16z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
        'phone' => '<rect x="7" y="2.5" width="10" height="19" rx="2.5"/><path d="M11 18.5h2"/>',
        'call' => '<path d="M5 4h3l1.5 4-2 1.5a11 11 0 0 0 7 7l1.5-2 4 1.5v3a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/>',
        'chat' => '<path d="M4 5h16v11H9l-4 3.5V16H4z"/><path d="M8 9.5h8M8 12.5h5"/>',
        'mail' => '<rect x="3" y="5.5" width="18" height="13" rx="2"/><path d="M3.5 6.5l8.5 6.5 8.5-6.5"/>',
        'clock' => '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
        'family' => '<circle cx="8" cy="7" r="2.5"/><circle cx="16" cy="7" r="2.5"/><circle cx="12" cy="13.5" r="2"/><path d="M3.5 19c.5-3.5 2.2-5.5 4.5-5.5M20.5 19c-.5-3.5-2.2-5.5-4.5-5.5M9 21c.3-2 1.4-3.5 3-3.5s2.7 1.5 3 3.5"/>',
        'chart' => '<path d="M4 4v16h16"/><path d="M7 15l3.5-4 3 2.5L19 7"/>',
        'drop' => '<path d="M12 3.5s6 6.4 6 10.5a6 6 0 0 1-12 0c0-4.1 6-10.5 6-10.5z"/><path d="M9.5 14.5a2.5 2.5 0 0 0 2.5 2.5"/>',
        'thermo' => '<path d="M10 4a2 2 0 1 1 4 0v9.3a4 4 0 1 1-4 0z"/><path d="M12 10v6"/>',
        'shield' => '<path d="M12 3l7 3v5.5c0 4.4-3 8-7 9.5-4-1.5-7-5.1-7-9.5V6z"/><path d="M9 12l2 2 4-4"/>',
        'list' => '<path d="M9 6h11M9 12h11M9 18h11"/><path d="M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>',
        'wifi' => '<path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0M8.8 16a5 5 0 0 1 6.4 0"/><path d="M12 19.5h.01"/>',
        'plug' => '<path d="M9 3v5M15 3v5"/><path d="M6 8h12v3a6 6 0 0 1-12 0z"/><path d="M12 17v4"/>',
        'check' => '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
        'form' => '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 8h6M9 12h6M9 16h3"/>',
        'pill' => '<rect x="3" y="8.5" width="18" height="7" rx="3.5" transform="rotate(-35 12 12)"/><path d="M9.7 8.7l4.6 6.6"/>',
        'alert' => '<path d="M12 4l9 16H3z"/><path d="M12 10v4M12 17h.01"/>',
        'wrench' => '<path d="M14.5 5.5a4 4 0 0 0 4.8 5.2l-8 8a2.1 2.1 0 0 1-3-3l8-8a4 4 0 0 0-1.8-2.2z"/>',
        'arrow' => '<path d="M5 12h14M13 6l6 6-6 6"/>',
        'offline' => '<path d="M3 3l18 18"/><path d="M8.8 16a5 5 0 0 1 4.5-.9M5.5 12.5a9.5 9.5 0 0 1 3.3-2M2.5 9a14 14 0 0 1 4-2.4M15.5 11.2a9.5 9.5 0 0 1 3 1.3M12.5 7.5a14 14 0 0 1 9 1.5"/>',
    ];
@endphp

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"
     stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" {{ $attributes->merge(['class' => 'h-6 w-6']) }}>{!! $paths[$name] ?? '' !!}</svg>
