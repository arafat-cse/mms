<?php

namespace App\Support;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Symfony\Component\HttpFoundation\Response as SymfonyResponse;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Bangla for the mobile API (/api/v1) only. The website stays English: its services keep producing
 * English text, and this class turns the human-readable parts of an API response into Bangla.
 *
 * - Fixed sentences come from lang/bn.json (key = the English text).
 * - Sentences with names / numbers inside are matched by the patterns below; names, medicine names,
 *   e-mail addresses and passwords are kept exactly as they are.
 * - Numbers that belong to the sentence itself are written with Bangla digits.
 * - Codes and data (keys, times, dates, ids) are never touched: only the fields in HUMAN_KEYS.
 */
class Bangla
{
    /**
     * Response fields that hold text for people. Everything else is data and stays as it is.
     */
    public const HUMAN_KEYS = [
        'message', 'label', 'today_text', 'summary', 'disclaimer', 'help', 'safety_note',
        'signal', 'days_label', 'slot_label', 'slot_labels',
    ];

    private const DIGITS = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

    private const DAYS_SHORT = [
        'Sun' => 'রবি', 'Mon' => 'সোম', 'Tue' => 'মঙ্গল', 'Wed' => 'বুধ',
        'Thu' => 'বৃহস্পতি', 'Fri' => 'শুক্র', 'Sat' => 'শনি',
    ];

    private const DAYS_LONG = [
        'Sunday' => 'রবিবার', 'Monday' => 'সোমবার', 'Tuesday' => 'মঙ্গলবার', 'Wednesday' => 'বুধবার',
        'Thursday' => 'বৃহস্পতিবার', 'Friday' => 'শুক্রবার', 'Saturday' => 'শনিবার',
    ];

    private const MONTHS = [
        'January' => 'জানুয়ারি', 'February' => 'ফেব্রুয়ারি', 'March' => 'মার্চ', 'April' => 'এপ্রিল',
        'May' => 'মে', 'June' => 'জুন', 'July' => 'জুলাই', 'August' => 'আগস্ট',
        'September' => 'সেপ্টেম্বর', 'October' => 'অক্টোবর', 'November' => 'নভেম্বর', 'December' => 'ডিসেম্বর',
    ];

    /**
     * @var array<string, string>|null
     */
    private static ?array $dictionary = null;

    /**
     * 0-9 → ০-৯.
     */
    public static function digits(string $text): string
    {
        return strtr($text, ['0' => '০', '1' => '১', '2' => '২', '3' => '৩', '4' => '৪',
            '5' => '৫', '6' => '৬', '7' => '৭', '8' => '৮', '9' => '৯']);
    }

    /**
     * ০-৯ → 0-9 (for Bangla text the app sends back, e.g. a compartment name).
     */
    public static function asciiDigits(string $text): string
    {
        return strtr($text, array_flip(array_combine(range(0, 9), self::DIGITS)));
    }

    /**
     * @return array<string, string>
     */
    public static function dictionary(): array
    {
        if (self::$dictionary === null) {
            $path = lang_path('bn.json');
            $decoded = is_file($path) ? json_decode((string) file_get_contents($path), true) : null;
            self::$dictionary = is_array($decoded) ? $decoded : [];
        }

        return self::$dictionary;
    }

    /**
     * Bangla version of one English text. Unknown text is returned unchanged.
     */
    public static function text(string $english): string
    {
        if ($english === '') {
            return $english;
        }

        $dictionary = self::dictionary();
        if (isset($dictionary[$english])) {
            return $dictionary[$english];
        }

        foreach (self::patterns() as $regex => $translate) {
            if (preg_match($regex, $english, $match) === 1) {
                return $translate($match);
            }
        }

        // Already Bangla (Laravel's own Bangla validation lines, Carbon's "৩ মিনিট আগে"): only the digits.
        if (preg_match('/\p{Bengali}/u', $english) === 1) {
            return self::digits($english);
        }

        return $english;
    }

    /**
     * An English compartment name typed back by the app in Bangla ("সকাল" → "Morning").
     */
    public static function englishSlotName(string $name): string
    {
        $reverse = [];
        foreach (['Morning', 'Noon', 'Afternoon', 'Evening', 'Night', 'Bedtime'] as $english) {
            $reverse[self::dictionary()[$english] ?? $english] = $english;
        }

        $trimmed = trim($name);
        if (isset($reverse[$trimmed])) {
            return $reverse[$trimmed];
        }

        if (preg_match('/^খোপ ([০-৯0-9]+)$/u', $trimmed, $match) === 1) {
            return 'Compartment '.self::asciiDigits($match[1]);
        }

        return $name;
    }

    /**
     * Translate the human-readable fields of an API response (JSON or CSV download).
     */
    public static function response(SymfonyResponse $response): SymfonyResponse
    {
        if ($response instanceof JsonResponse) {
            $data = $response->getData(true);
            if (is_array($data)) {
                $response->setEncodingOptions($response->getEncodingOptions() | JSON_UNESCAPED_UNICODE);
                $response->setData(self::walk($data));
            }

            return $response;
        }

        if ($response instanceof StreamedResponse && str_contains((string) $response->headers->get('Content-Type'), 'text/csv')) {
            return self::csv($response);
        }

        return $response;
    }

    /**
     * @param  array<mixed>  $data
     * @return array<mixed>
     */
    private static function walk(array $data, bool $human = false): array
    {
        foreach ($data as $key => $value) {
            $isHuman = $human || (is_string($key) && in_array($key, self::HUMAN_KEYS, true)) || $key === 'errors';

            if (is_array($value)) {
                // Inside "errors" and "slot_labels" every string is text for people.
                $data[$key] = self::walk($value, $human || $key === 'errors' || $key === 'slot_labels');
            } elseif (is_string($value) && $isHuman) {
                $data[$key] = self::text($value);
            }
        }

        return $data;
    }

    /**
     * CSV download: only the header row is translated; the data rows stay as they are.
     */
    private static function csv(StreamedResponse $response): SymfonyResponse
    {
        ob_start();
        $response->sendContent();
        $content = (string) ob_get_clean();

        $bom = "\xEF\xBB\xBF";
        $hasBom = str_starts_with($content, $bom);
        $body = $hasBom ? substr($content, 3) : $content;

        $end = strpos($body, "\n");
        $headerLine = $end === false ? $body : substr($body, 0, $end);
        $rest = $end === false ? '' : substr($body, $end);

        $columns = array_map(fn ($cell) => self::text((string) $cell), str_getcsv(rtrim($headerLine, "\r"), ',', '"', ''));
        $handle = fopen('php://temp', 'r+');
        fputcsv($handle, $columns, ',', '"', '');
        rewind($handle);
        $translatedHeader = rtrim((string) stream_get_contents($handle), "\n");
        fclose($handle);

        $translated = new Response(($hasBom ? $bom : '').$translatedHeader.$rest, $response->getStatusCode());
        foreach ($response->headers->all() as $name => $values) {
            $translated->headers->set($name, $values);
        }

        return $translated;
    }

    /**
     * "08:00, 13:00 and 20:00 (Mon, Wed)" → "০৮:০০, ১৩:০০ ও ২০:০০ (সোম, বুধ)".
     */
    private static function when(string $when): string
    {
        $days = '';
        if (preg_match('/^(.*) \(((?:Sun|Mon|Tue|Wed|Thu|Fri|Sat)(?:, (?:Sun|Mon|Tue|Wed|Thu|Fri|Sat))*)\)$/', $when, $match) === 1) {
            $when = $match[1];
            $days = ' ('.self::dayList($match[2]).')';
        }

        return self::digits(str_replace(' and ', ' ও ', $when)).$days;
    }

    private static function dayList(string $list): string
    {
        return implode(', ', array_map(fn ($day) => self::DAYS_SHORT[$day] ?? $day, explode(', ', $list)));
    }

    /**
     * "3 minutes ago" in English (in case Carbon was not in Bangla) → "৩ মিনিট আগে".
     */
    private static function ago(string $text): string
    {
        if (preg_match('/^(\d+) (second|minute|hour|day|week|month|year)s? ago$/', $text, $match) === 1) {
            $unit = ['second' => 'সেকেন্ড', 'minute' => 'মিনিট', 'hour' => 'ঘণ্টা', 'day' => 'দিন',
                'week' => 'সপ্তাহ', 'month' => 'মাস', 'year' => 'বছর'][$match[2]];

            return self::digits($match[1]).' '.$unit.' আগে';
        }

        return self::digits($text);
    }

    /**
     * @return array<string, callable(array<int, string>): string>
     */
    private static function patterns(): array
    {
        $days = 'Sun|Mon|Tue|Wed|Thu|Fri|Sat';

        return [
            // Laravel's "First error (and 2 more errors)".
            '/^(.+) \(and (\d+) more errors?\)$/s' => fn ($m) => self::text($m[1]).' (আরও '.self::digits($m[2]).'টি ভুল)',

            '/^Compartment (\d+)$/' => fn ($m) => 'খোপ '.self::digits($m[1]),

            "/^((?:{$days})(?:, (?:{$days}))*)$/" => fn ($m) => self::dayList($m[1]),

            '/^('.implode('|', array_keys(self::DAYS_LONG)).'), (\d{1,2}) ('.implode('|', array_keys(self::MONTHS)).')$/'
                => fn ($m) => self::DAYS_LONG[$m[1]].', '.self::digits($m[2]).' '.self::MONTHS[$m[3]],

            '/^UTC([+-])(\d{2}):(\d{2})(?: · (.+))?$/u' => fn ($m) => 'UTC'.$m[1].self::digits($m[2]).':'.self::digits($m[3])
                .(isset($m[4]) ? ' · '.(self::dictionary()[$m[4]] ?? $m[4]) : ''),

            // Board alerts (Services\BoardAlerts).
            "/^(.+)'s box: storage temperature alarm(?: \\((-?[\\d.]+) °C\\))?\\. Check the medicine\\.$/u"
                => fn ($m) => "{$m[1]}-এর বক্স: সংরক্ষণের তাপমাত্রা সতর্কতা"
                    .(isset($m[2]) && $m[2] !== '' ? ' ('.self::digits($m[2]).' °C)' : '').'। ওষুধটি দেখে নিন।',
            '/^(.+) missed (\d+) doses? today\.$/' => fn ($m) => "{$m[1]} আজ ".self::digits($m[2]).'টি ডোজ খাননি।',
            "/^(.+)'s last glucose was (LOW|HIGH): (\\d+) mg\\/dL\\.$/"
                => fn ($m) => "{$m[1]}-এর সর্বশেষ গ্লুকোজ ".($m[2] === 'LOW' ? 'কম' : 'বেশি').': '.self::digits($m[3]).' mg/dL।',
            "/^(.+)'s box is offline \\((has not connected yet|last seen (.+))\\)\\. Reminders may not reach it\\.$/u"
                => fn ($m) => "{$m[1]}-এর বক্স অফলাইন ("
                    .($m[2] === 'has not connected yet' ? 'এখনও সংযুক্ত হয়নি' : 'শেষ দেখা গেছে '.self::ago($m[3]))
                    .')। রিমাইন্ডার বক্সে না-ও পৌঁছাতে পারে।',

            // Add-medicine summary (Support\ScheduleSummary).
            '/^(.+) has no box yet\. Once a box is given it will beep at (.+)\.$/'
                => fn ($m) => "{$m[1]}-এর এখনও বক্স নেই। বক্স দেওয়া হলে সেটি ".self::when($m[2]).'-এ বাজবে।',
            "/^(.+)'s box will beep at (.+?)(?: and light compartment (\\d+))?\\.$/"
                => fn ($m) => "{$m[1]}-এর বক্স ".self::when($m[2]).'-এ বাজবে'
                    .(isset($m[3]) && $m[3] !== '' ? ' এবং '.self::digits($m[3]).' নম্বর খোপের বাতি জ্বলবে' : '').'।',

            // Compartment rules (Services\SlotAllocator) and the API controllers.
            '/^(.+) has no box yet\. Give a box first, or choose "No compartment"\.$/'
                => fn ($m) => "{$m[1]}-এর এখনও বক্স নেই। আগে একটি বক্স দিন, অথবা \"কোনো খোপ নয়\" বেছে নিন।",
            '/^This box has compartments 1 to (\d+)\.$/' => fn ($m) => 'এই বক্সে ১ থেকে '.self::digits($m[1]).' নম্বর পর্যন্ত খোপ আছে।',
            '/^(.+) Choose another compartment for this medicine first\.$/s'
                => fn ($m) => self::text($m[1]).' আগে এই ওষুধের জন্য অন্য একটি খোপ বেছে নিন।',
            '/^(.+) already has a box\.$/' => fn ($m) => "{$m[1]}-এর আগে থেকেই একটি বক্স আছে।",
            '/^Too many tries\. Please wait (\d+) seconds and try again\.$/'
                => fn ($m) => 'অনেকবার চেষ্টা হয়েছে। '.self::digits($m[1]).' সেকেন্ড পরে আবার চেষ্টা করুন।',
            '/^Please check the number\. A glucose reading is usually between (\d+) and (\d+) mg\/dL\.$/'
                => fn ($m) => 'সংখ্যাটি আবার দেখুন। গ্লুকোজ সাধারণত '.self::digits($m[1]).' থেকে '.self::digits($m[2]).' mg/dL-এর মধ্যে হয়।',

            // The ready-to-send login text (family logins). Address, e-mail and password stay as they are.
            "/^Hello (.+),\\nHere is your login for the (.+) SmartMMS account\\.\\n\\nWebsite: (\\S+)\\nEmail: (\\S+)\\nTemporary password: (\\S+)\\n\\nYou will be asked to choose your own password when you log in\\.$/s"
                => fn ($m) => "আসসালামু আলাইকুম {$m[1]},\n"
                    ."{$m[2]}-এর SmartMMS অ্যাকাউন্টে আপনার লগইন নিচে দেওয়া হলো।\n\n"
                    ."ওয়েবসাইট: {$m[3]}\n"
                    ."ইমেইল: {$m[4]}\n"
                    ."অস্থায়ী পাসওয়ার্ড: {$m[5]}\n\n"
                    .'লগ ইন করলে আপনাকে নিজের একটি পাসওয়ার্ড বেছে নিতে বলা হবে।',
        ];
    }
}
