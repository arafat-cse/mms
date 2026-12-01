<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Company and support details
    |--------------------------------------------------------------------------
    |
    | Shown on the public website, error pages and the device setup sheet.
    | Change them in .env, never in the views.
    |
    */

    // Times are stored in UTC; screens without a box timezone (company admin) show this one.
    'timezone' => env('DISPLAY_TIMEZONE', 'Asia/Dhaka'),

    // Local-day offset (minutes east of UTC) for a member who has no box yet. 360 = Asia/Dhaka.
    'default_tz_offset_min' => (int) env('DEFAULT_TZ_OFFSET_MIN', 360),

    'company_name' => env('COMPANY_NAME', 'SmartMMS'),
    'support_phone' => env('SUPPORT_PHONE', '+880 1700-000000'),
    'support_whatsapp' => env('SUPPORT_WHATSAPP', '+880 1700-000000'),
    'support_email' => env('SUPPORT_EMAIL', 'support@smartmms.test'),
    'support_hours' => env('SUPPORT_HOURS', 'Sat-Thu, 9:00 AM - 6:00 PM (Dhaka time)'),

    // The company (super admin) login created by SuperAdminSeeder.
    'superadmin' => [
        'name' => env('SUPERADMIN_NAME', 'Super Admin'),
        'email' => env('SUPERADMIN_EMAIL', 'superadmin@smartmms.test'),
        'password' => (string) env('SUPERADMIN_PASSWORD', ''),
    ],

    /*
    |--------------------------------------------------------------------------
    | Website address for the box
    |--------------------------------------------------------------------------
    |
    | Printed on the device setup sheet and typed into the box setup portal. For a local
    | demo use the PC's LAN address (for example http://192.168.0.10:8000), because the
    | box cannot reach "localhost". Falls back to APP_URL.
    |
    */

    'website_address' => rtrim((string) (env('WEBSITE_ADDRESS') ?: env('APP_URL', 'http://localhost')), '/'),

    /*
    |--------------------------------------------------------------------------
    | Push alerts to the mobile app (Firebase Cloud Messaging)
    |--------------------------------------------------------------------------
    |
    | driver: "fcm" sends for real, "log" writes the alerts to the log (development),
    | "null" drops them. FCM needs the Firebase service account JSON key file.
    | The scheduler runs `smartmms:push-alerts` every minute.
    |
    */

    'push' => [
        'driver' => env('PUSH_DRIVER', 'log'),
        'fcm' => [
            'credentials' => env('FCM_CREDENTIALS'),
            'project_id' => env('FCM_PROJECT_ID'),
        ],
        // A dose that became "missed" longer ago than this is never pushed (no flood after a deploy).
        'missed_window_hours' => 6,
        // A box that has not checked in for this long is reported as offline (once per episode).
        'offline_after_minutes' => 60,
        // The "time for your medicine" push is only sent for a dose that became due within this many
        // minutes (no flood of old reminders after a deploy or when the scheduler was stopped).
        'due_window_minutes' => 15,
    ],

    /*
    |--------------------------------------------------------------------------
    | Doses closed from the phone or website
    |--------------------------------------------------------------------------
    |
    | A family can press "Taken" or "Missed" in the app / on the website. The box is told at its next
    | sync (box_notice_hours = how long a closed dose stays in the sync answer, the box ignores repeats).
    | early_minutes = how long before its time a dose may already be closed.
    |
    */

    'dose' => [
        'early_minutes' => 60,
        'box_notice_hours' => 12,
    ],

    /*
    |--------------------------------------------------------------------------
    | Prescription scan (mobile app)
    |--------------------------------------------------------------------------
    |
    | The app sends a photo of a prescription; Claude (Anthropic) reads it and the
    | family checks the result before anything is added. Needs ANTHROPIC_API_KEY;
    | without it the app falls back to typing the medicines next to the photo.
    | The photo is never stored.
    |
    */

    'prescription_scan' => [
        // "claude" reads with the Claude API; "fake" returns a sample prescription (try the app without a key).
        'driver' => env('PRESCRIPTION_SCAN_DRIVER', 'claude'),
        'api_key' => env('ANTHROPIC_API_KEY'),
        'model' => env('PRESCRIPTION_SCAN_MODEL', 'claude-opus-5-5'),
        'effort' => env('PRESCRIPTION_SCAN_EFFORT', 'high'),
        'max_kb' => 10240,
        'per_hour' => (int) env('PRESCRIPTION_SCAN_PER_HOUR', 20),
    ],

];
