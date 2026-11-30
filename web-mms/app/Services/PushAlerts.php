<?php

namespace App\Services;

use App\Models\Device;
use App\Models\DoseLog;
use App\Models\Family;
use App\Models\Member;
use App\Models\PushToken;
use App\Models\User;
use App\Services\Push\PushMessage;
use App\Services\Push\PushSender;
use App\Support\ApiToken;
use App\Support\Bangla;
use Carbon\CarbonTimeZone;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Finds what the family must know at once and pushes it to every phone of the family
 * (command smartmms:push-alerts, every minute):
 * - missed doses (grouped per member, each dose once, only the last few hours),
 * - storage temperature alarm (once per alarm),
 * - a box that has been offline for an hour (once per offline spell).
 * Only reads website data; it never changes doses, boxes or members.
 */
class PushAlerts
{
    public const KIND_MISSED = 'missed';

    public const KIND_TEMPERATURE = 'temperature';

    public const KIND_OFFLINE = 'offline';

    /**
     * @var array<int, Collection<int, PushToken>>
     */
    private array $recipients = [];

    public function __construct(private readonly PushSender $sender)
    {
    }

    /**
     * @return array{missed: int, temperature: int, offline: int, sent: int}
     */
    public function run(): array
    {
        $this->recipients = [];
        $counts = ['missed' => 0, 'temperature' => 0, 'offline' => 0, 'sent' => 0];

        $this->missed($counts);
        $this->temperature($counts);
        $this->offline($counts);

        // Keep the dedupe table small: a missed dose older than a week can never come back.
        DB::table('push_alerts_sent')
            ->where('kind', self::KIND_MISSED)
            ->where('sent_at', '<', now()->subDays(7))
            ->delete();

        return $counts;
    }

    /**
     * @param  array<string, int>  $counts
     */
    private function missed(array &$counts): void
    {
        $logs = DoseLog::query()
            ->where('status', DoseLog::STATUS_MISSED)
            // updated_at = when the dose became "missed" (box event or server sweep).
            ->where('updated_at', '>=', now()->subHours((int) config('smartmms.push.missed_window_hours', 6)))
            // A box that comes back online days later may report old doses: those are not news any more.
            ->where('scheduled_for', '>=', now()->subHours(24))
            ->with(['schedule.medicine', 'member.family', 'member.device'])
            ->orderBy('scheduled_for')
            ->get();

        foreach ($logs->groupBy('member_id') as $memberLogs) {
            /** @var Member|null $member */
            $member = $memberLogs->first()->member;
            $fresh = $memberLogs->filter(fn (DoseLog $log) => $this->claim(self::KIND_MISSED, 'dose:'.$log->id));

            if ($member === null || $fresh->isEmpty() || ! $this->familyActive($member->family)) {
                continue;
            }

            $counts['missed']++;
            $data = [
                'type' => self::KIND_MISSED,
                'member_id' => (string) $member->id,
                'route' => '/home',
            ];
            if ($fresh->count() === 1) {
                $data['dose_id'] = (string) $fresh->first()->id;
            }
            if ($member->device !== null) {
                $data['device_id'] = (string) $member->device->id;
            }

            $counts['sent'] += $this->push($member->family, $data, fn (string $locale) => $this->missedText($member, $fresh, $locale), $member->id);
        }
    }

    /**
     * @param  Collection<int, DoseLog>  $logs
     * @return array{0: string, 1: string}
     */
    private function missedText(Member $member, Collection $logs, string $locale): array
    {
        $timezone = CarbonTimeZone::createFromMinuteOffset(
            (int) ($member->device?->tz_offset_min ?? config('smartmms.default_tz_offset_min', 360))
        );
        $number = fn ($value) => $locale === 'bn' ? Bangla::digits((string) $value) : (string) $value;
        $time = fn (DoseLog $log) => $number($log->scheduled_for->copy()->setTimezone($timezone)->format('H:i'));
        $medicine = fn (DoseLog $log) => $log->schedule?->medicine?->label() ?? '';
        $title = __('push.missed_title', [], $locale);

        if ($logs->count() === 1) {
            $log = $logs->first();
            $slot = $log->schedule?->medicine?->slot;
            $key = $slot !== null ? 'push.missed_one' : 'push.missed_one_no_slot';

            return [$title, __($key, [
                'name' => $member->name,
                'medicine' => $medicine($log),
                'time' => $time($log),
                'slot' => $slot !== null ? $number($slot) : '',
            ], $locale)];
        }

        $list = $logs->map(fn (DoseLog $log) => __('push.missed_item', [
            'medicine' => $medicine($log),
            'time' => $time($log),
        ], $locale))->implode(__('push.list_separator', [], $locale));

        return [$title, __('push.missed_many', [
            'name' => $member->name,
            'count' => $number($logs->count()),
            'list' => $list,
        ], $locale)];
    }

    /**
     * @param  array<string, int>  $counts
     */
    private function temperature(array &$counts): void
    {
        $alarming = Device::query()
            ->where('temp_alarm', true)
            ->whereNotNull('family_id')
            ->with(['member', 'family'])
            ->get();

        // An alarm that has cleared can be pushed again the next time.
        DB::table('push_alerts_sent')
            ->where('kind', self::KIND_TEMPERATURE)
            ->whereNotIn('subject', $alarming->map(fn (Device $device) => 'device:'.$device->id)->all())
            ->delete();

        foreach ($alarming as $device) {
            if (! $this->claim(self::KIND_TEMPERATURE, 'device:'.$device->id) || ! $this->familyActive($device->family)) {
                continue;
            }

            $counts['temperature']++;
            $data = [
                'type' => self::KIND_TEMPERATURE,
                'member_id' => (string) ($device->member_id ?? ''),
                'device_id' => (string) $device->id,
                'route' => '/boxes',
            ];

            $counts['sent'] += $this->push($device->family, $data, function (string $locale) use ($device) {
                $number = fn ($value) => $locale === 'bn' ? Bangla::digits((string) $value) : (string) $value;
                $box = $this->boxName($device, $locale);

                $body = $device->last_temp_c === null
                    ? __('push.temperature_body_no_reading', ['box' => $box], $locale)
                    : __('push.temperature_body', [
                        'box' => $box,
                        'temp' => $number(number_format((float) $device->last_temp_c, 1)),
                        'min' => $number(self::trimNumber((float) $device->temp_min)),
                        'max' => $number(self::trimNumber((float) $device->temp_max)),
                    ], $locale);

                return [__('push.temperature_title', [], $locale), $body];
            }, $device->member_id);
        }
    }

    /**
     * @param  array<string, int>  $counts
     */
    private function offline(array &$counts): void
    {
        $minutes = (int) config('smartmms.push.offline_after_minutes', 60);

        // An offline spell ends when the box checks in after the alert: then it can be pushed again.
        $open = DB::table('push_alerts_sent')->where('kind', self::KIND_OFFLINE)->get();
        foreach ($open as $row) {
            $device = Device::query()->find((int) substr($row->subject, strlen('device:')));
            $back = $device === null
                || $device->member_id === null
                || ($device->last_seen_at !== null && $device->last_seen_at->gt($row->sent_at));
            if ($back) {
                DB::table('push_alerts_sent')->where('id', $row->id)->delete();
            }
        }

        $devices = Device::query()
            ->whereNotNull('member_id')
            ->whereNotNull('family_id')
            ->whereNotNull('last_seen_at')
            ->where('last_seen_at', '<', now()->subMinutes($minutes))
            ->with(['member', 'family'])
            ->get();

        foreach ($devices as $device) {
            if (! $this->claim(self::KIND_OFFLINE, 'device:'.$device->id) || ! $this->familyActive($device->family)) {
                continue;
            }

            $counts['offline']++;
            $hours = max(1, intdiv((int) $device->last_seen_at->diffInMinutes(now(), true), 60));
            $data = [
                'type' => self::KIND_OFFLINE,
                'member_id' => (string) $device->member_id,
                'device_id' => (string) $device->id,
                'route' => '/home',
            ];

            $counts['sent'] += $this->push($device->family, $data, function (string $locale) use ($device, $hours) {
                $count = $locale === 'bn' ? Bangla::digits((string) $hours) : $hours;

                return [__('push.offline_title', [], $locale), __('push.offline_body', [
                    'box' => $this->boxName($device, $locale),
                    'duration' => trans_choice('push.hours', $hours, ['count' => $count], $locale),
                ], $locale)];
            }, $device->member_id);
        }
    }

    /**
     * Mark an alert as handled. False when it was already handled (pushed before).
     */
    private function claim(string $kind, string $subject): bool
    {
        return DB::table('push_alerts_sent')->insertOrIgnore([
            'kind' => $kind,
            'subject' => $subject,
            'sent_at' => now(),
        ]) === 1;
    }

    private function familyActive(?Family $family): bool
    {
        return $family !== null && $family->active;
    }

    /**
     * Send to every phone of the family, each in its own language. Returns the number of phones reached.
     * A member login only gets alerts about its own member (or that member's box).
     *
     * @param  array<string, string>  $data
     * @param  callable(string): array{0: string, 1: string}  $text
     */
    private function push(Family $family, array $data, callable $text, ?int $memberId = null): int
    {
        $texts = [];
        $reached = 0;

        foreach ($this->recipientsOf($family) as $token) {
            $only = $token->user->memberId();
            if ($only !== null && $only !== $memberId) {
                continue;
            }

            $locale = $token->locale === 'bn' ? 'bn' : 'en';
            $texts[$locale] ??= $text($locale);
            [$title, $body] = $texts[$locale];

            if ($this->sender->send($token, new PushMessage($title, $body, $data))) {
                $reached++;
            }
        }

        return $reached;
    }

    /**
     * Phones of the family's switched-on logins whose app login is still valid
     * (not logged out, password not changed since, no temporary password).
     *
     * @return Collection<int, PushToken>
     */
    private function recipientsOf(Family $family): Collection
    {
        return $this->recipients[$family->id] ??= PushToken::query()
            ->whereHas('user', fn ($query) => $query
                ->where('family_id', $family->id)
                ->where('active', true)
                ->where('must_change_password', false)
                ->whereIn('role', [User::ROLE_FAMILY_OWNER, User::ROLE_FAMILY_USER]))
            ->with(['user', 'accessToken'])
            ->get()
            ->filter(fn (PushToken $token) => $token->accessToken instanceof PersonalAccessToken
                && ApiToken::matchesPassword($token->accessToken, $token->user))
            ->values();
    }

    private function boxName(Device $device, string $locale): string
    {
        return $device->member !== null
            ? __('push.box_of', ['name' => $device->member->name], $locale)
            : __('push.box_serial', ['serial' => $device->serial], $locale);
    }

    private static function trimNumber(float $value): string
    {
        return rtrim(rtrim(number_format($value, 1, '.', ''), '0'), '.');
    }
}
