{{-- Drawing of the real SmartMMS box: four compartments named in Bangla, the morning one lit, the two buttons. --}}
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 440 300" role="img" aria-label="A SmartMMS box with four compartments. The morning compartment is lit." {{ $attributes->merge(['class' => 'w-full']) }}>
    <defs>
        <radialGradient id="glow" cx="50%" cy="50%" r="50%">
            <stop offset="0%" stop-color="#fde047" stop-opacity=".9"/>
            <stop offset="100%" stop-color="#fde047" stop-opacity="0"/>
        </radialGradient>
        <linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stop-color="#ffffff"/>
            <stop offset="1" stop-color="#e8edf3"/>
        </linearGradient>
    </defs>

    {{-- shadow + body --}}
    <ellipse cx="220" cy="282" rx="190" ry="10" fill="#0f172a" opacity=".08"/>
    <rect x="30" y="40" width="380" height="235" rx="26" fill="url(#body)" stroke="#cbd5e1" stroke-width="2"/>
    <rect x="22" y="22" width="396" height="34" rx="17" fill="#ffffff" stroke="#cbd5e1" stroke-width="2"/>

    {{-- compartments --}}
    @foreach ([[48, 'সকাল', true], [138, 'দুপুর', false], [228, 'সন্ধ্যা', false], [318, 'রাত', false]] as [$x, $label, $lit])
        <rect x="{{ $x }}" y="70" width="76" height="118" rx="14" fill="{{ $lit ? '#fffbea' : '#f8fafc' }}" stroke="{{ $lit ? '#eab308' : '#d6dde6' }}" stroke-width="2"/>
        <text x="{{ $x + 38 }}" y="98" text-anchor="middle" font-size="15" font-weight="600" fill="#334155" font-family="Hind Siliguri, sans-serif">{{ $label }}</text>
        <ellipse cx="{{ $x + 26 }}" cy="140" rx="11" ry="6" fill="#fca5a5" opacity=".9"/>
        <ellipse cx="{{ $x + 50 }}" cy="150" rx="9" ry="5.5" fill="#93c5fd" opacity=".9"/>
        @if ($lit)
            <circle cx="{{ $x + 38 }}" cy="208" r="26" fill="url(#glow)"/>
        @endif
        <circle cx="{{ $x + 38 }}" cy="208" r="8" fill="{{ $lit ? '#facc15' : '#e2e8f0' }}" stroke="{{ $lit ? '#ca8a04' : '#cbd5e1' }}" stroke-width="1.5"/>
    @endforeach

    {{-- buttons --}}
    <rect x="96" y="232" width="120" height="28" rx="14" fill="#16a34a"/>
    <text x="156" y="251" text-anchor="middle" font-size="13" font-weight="700" fill="#fff" font-family="Hind Siliguri, sans-serif" letter-spacing=".5">CONFIRM</text>
    <rect x="226" y="232" width="96" height="28" rx="14" fill="#fff" stroke="#94a3b8" stroke-width="1.5"/>
    <text x="274" y="251" text-anchor="middle" font-size="13" font-weight="700" fill="#475569" font-family="Hind Siliguri, sans-serif" letter-spacing=".5">SNOOZE</text>
</svg>
