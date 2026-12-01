# SmartMMS mobile API (`/api/v1`)

Contract between the Laravel website and the Flutter app in this folder. Both sides must follow it exactly.
Only **family logins** (`family_owner`, `family_user`) can use it. The company admin stays on the website.

## General rules

- Base URL: `{WEBSITE}/api/v1`. All requests send `Accept: application/json`; bodies are JSON.
- Auth: `Authorization: Bearer {token}` (Laravel Sanctum personal access token, from `POST /auth/login`).
- Times: every timestamp is UTC ISO 8601 (`2026-11-27T02:00:00Z`). Where the website shows a local time, the API **also** sends it already converted to the member's box timezone: `local_date` (`YYYY-MM-DD`), `local_time` (`HH:MM`). The app shows the `local_*` values and never converts by itself.
- Lists that can grow are paginated: `{ "data": [...], "meta": { "current_page", "last_page", "per_page", "total" } }`. Query `?page=N`.
- Writes reuse the website's rules (form requests, policies, services), so the error texts are the same as on the website.

### Errors

| HTTP | Body | When |
|---|---|---|
| 401 | `{ "message": "Unauthenticated." }` | No / bad / deleted token |
| 401 | `{ "message": "...", "code": "account_disabled" }` | Login or family switched off (its tokens are deleted) |
| 401 | `{ "message": "Your password was changed. Please log in again.", "code": "password_changed" }` | The password was changed or reset (on the website, by the owner or by the company) after this app logged in. The token is deleted; show the login screen |
| 403 | `{ "message": "...", "code": "must_change_password" }` | Temporary password still in use. Allowed: `GET /me`, `PUT /me/password`, `POST /auth/logout` |
| 403 | `{ "message": "..." }` | Not allowed (other family, another member for a member login, owner-only action, company login) |
| 404 | `{ "message": "Not found." }` | |
| 422 | `{ "message": "...", "errors": { "field": ["text"] } }` | Validation; field names are the request field names |
| 429 | `{ "message": "Too many attempts..." }` | Throttle |

## Shared objects

```jsonc
// User
{ "id": 1, "name": "Karim", "email": "owner@x.com", "role": "family_owner", "is_owner": true, "must_change_password": false,
  "member_id": null,                 // Phase 18: set = member login (sees only this member); null = whole family
  "member": null }                   // member login: { "id": 4, "name": "Rahim", "color": "#006699" }

// Family
{ "id": 1, "name": "Rahman Family", "has_diabetic_member": true }   // member login: only whether its own member is diabetic

// BoxBrief
{ "id": 3, "serial": "SMMS-0001", "name": "Father's box", "slot_count": 4,
  "status": "online",                // online | offline | never
  "last_seen_at": "…Z|null", "temp_alarm": false, "time_valid": true }

// MemberBrief
{ "id": 2, "name": "Father", "color": "#2563eb" }

// Member
{ "id": 2, "name": "Father", "relation": "Father", "age": 68, "color": "#2563eb", "notes": null,
  "type": "diabetic",                // general | diabetic
  "diabetes_type": "type2", "glucose_low": 70, "glucose_high": 180,
  "box": BoxBrief | null }

// Status (same labels as the website, DoseStatus)
{ "key": "confirmed", "label": "Taken", "tone": "green" }
// key: confirmed | missed | snoozed | due | pending ; tone: green | red | amber | gray ; label without emoji

// Dose (one dose_logs row)
{ "id": 10, "schedule_id": 4, "member": MemberBrief,
  "medicine": { "id": 1, "name": "Metformin", "strength": "500 mg", "kind": "oral" },
  "slot": 1, "slot_label": "Morning",          // slot null = no compartment
  "dose_text": "1 tablet", "insulin_units": null, "insulin_type": null,
  "meal": "after_meal",                         // any | before_meal | after_meal
  "scheduled_for": "…Z", "local_date": "2026-11-27", "local_time": "08:00",
  "status": Status, "confirmed_at": "…Z|null", "confirmed_local_time": "08:03|null", "snooze_count": 0 }

// Schedule (one dose time)
{ "id": 4, "medicine_id": 1, "time": "08:00", "days": [0,1,2,3,4,5,6], "days_label": "Every day",
  "dose_text": "1 tablet", "insulin_units": null, "meal": "after_meal",
  "start_date": "2026-11-01|null", "end_date": null, "enabled": true }

// Medicine
{ "id": 1, "member_id": 2, "name": "Metformin", "strength": "500 mg", "kind": "oral",   // oral | insulin
  "insulin_type": null, "notes": null, "slot": 1, "slot_label": "Morning", "active": true,
  "schedules": [Schedule] }

// Box (full, Boxes page)
BoxBrief + {
  "member": MemberBrief | null, "rssi": -60, "signal": "Good", "firmware": "1.0.0",
  "last_temp_c": 5.2, "temperature": { "state": "in_range", "label": "In range", "tone": "green" },
  "slot_labels": ["Morning","Noon","Evening","Night"],
  "settings": { "tz_offset_min": 360, "snooze_minutes": 10, "missed_after_minutes": 30, "sync_interval_sec": 60,
                "buzzer_enabled": true, "temp_monitor": false, "temp_min": 2.0, "temp_max": 8.0 },
  "test_pending": false,
  "can_unassign": true,                       // owner only
  "give_to": [MemberBrief]                    // members without a box (only when the box is free)
}

// GlucoseReading
{ "id": 5, "member_id": 2, "value_mgdl": 140, "context": "fasting",  // fasting|before_meal|after_meal|bedtime|random
  "level": { "key": "in_range", "label": "In range", "tone": "green" },   // low|in_range|high
  "measured_at": "…Z", "local_date": "2026-11-27", "local_time": "07:30",
  "note": null, "entered_by": "Karim" }

// Login (family logins page)
{ "id": 7, "name": "Rina", "email": "rina@x.com", "role": "family_user", "is_owner": false,
  "active": true, "must_change_password": true,
  "member_id": 4, "member": { "id": 4, "name": "Rahim", "color": "#006699" },   // null / null = whole family
  "created_at": "…Z" }
```

## Endpoints

### Auth and profile
| Method | Path | Body | Response |
|---|---|---|---|
| POST | `/auth/login` | `email, password, device_name` | `{ token, user: User, family: Family }`. Wrong email/password or a company login → 422 `errors.email = ["Wrong email or password."]` (neutral). Right password but switched off → 422 `errors.email` = "This login is switched off. Please contact support." / "This family account is switched off. Please contact support." (same as the website). 5 wrong tries per minute → 422 "Too many tries. Please wait N seconds and try again." |
| POST | `/auth/logout` | – | 204, deletes the current token |
| GET | `/me` | – | `{ user: User, family: Family }` |
| PUT | `/me` | `name` | `{ user }` |
| PUT | `/me/password` | `current_password, password, password_confirmation` | 204. Clears `must_change_password`. Other tokens of this user are deleted |

### Board (home)
`GET /board` →
```jsonc
{ "today_text": "Friday, 27 November",
  "alerts": [ { "tone": "red", "type": "missed", "message": "Father missed 1 dose today." } ],
  "members": [ { "member": Member, "doses": [Dose], "taken": 1, "total": 3 } ] }
```
(Alerts = the website's `BoardAlerts`, red first then amber; `type`: temperature | missed | glucose | offline | other. No `member_id`. Empty list = "No problems right now".)

### Doses: Taken / Missed from the phone
The phone controls the same doses as the box. The box hears about it at its next sync (within `sync_interval_sec`, 60 s by default) and stops its buzzer and light.

| Method | Path | Notes |
|---|---|---|
| POST | `/doses/{id}/confirm` | Taken → `Dose` (`status.key = confirmed`). Also allowed for a dose already `missed` (taken late). Twice = same result. |
| POST | `/doses/{id}/miss` | Missed → `Dose`. A dose already taken → 422 `errors.dose`. Twice = same result. |

Both: a dose more than 60 minutes in the future → 422 `errors.dose` ("It is not time for this dose yet."). Another family's dose, or (member login) another member's → 403; unknown id → 404. The `Dose` ids come from `/board`, `/history`, `/diabetes/{member}`.

### Members
| Method | Path | Notes |
|---|---|---|
| GET | `/members` | `[Member]` |
| GET | `/members/form-options?member={id?}` | `{ colors: ["#006699",…], relations: ["mother","father",…,"other"] (lowercase, same list as the website), diabetes_types: ["type1","type2","gestational","other"], free_boxes: [BoxBrief] }` (free boxes of the family + the member's own box). Another family's `member` → 403 |
| GET | `/members/{id}` | `Member` |
| POST | `/members` | `name, relation, age, color, notes, type, diabetes_type, glucose_low, glucose_high, device_id` → 201 `Member` |
| PUT | `/members/{id}` | same → `Member`. Send the current `device_id` to keep the box; `null` takes it away (owner only, otherwise 403 and nothing is saved) |
| DELETE | `/members/{id}` | owner only → 204 |

### Medicines and dose times
| Method | Path | Notes |
|---|---|---|
| GET | `/medicines?member={id}` | `{ member: Member, medicines: [Medicine], week: { rows: [ { time: "08:00", days: [ [ {medicine_id, name, slot} ], … 7 lists Sun..Sat ] } ] } }`. Without `member` → first member. Another family's `member` → 403. No members yet → `{ message: "Add a family member first. …", member: null, medicines: [], week: { rows: [] } }` |
| GET | `/members/{id}/compartments` | `[ { number: 1, label: "Morning", contents: ["Metformin"] } ]` (names of active medicines in it; empty list if no box) |
| POST | `/medicines` | Wizard in one call: `member_id, name, strength, kind, insulin_type, notes, slot (null = no compartment), times: ["08:00","20:00"], days: [0..6], dose_text, insulin_units, meal, start_date, end_date` → 201 `{ medicine: Medicine, summary: "Father's box will beep at 08:00 and 20:00 and light compartment 1." }` |
| GET | `/medicines/{id}` | `Medicine` |
| PUT | `/medicines/{id}` | `name, strength, insulin_type, notes, slot` → `Medicine` |
| PATCH | `/medicines/{id}/toggle` | switch off / on → `Medicine`. Switching on when its compartment is not usable any more → 422 `errors.slot` |
| DELETE | `/medicines/{id}` | 204 (removes its history) |
| POST | `/medicines/{id}/times` | `times[], days[], dose_text, insulin_units, meal, start_date, end_date` → 201 `[Schedule]` |
| PUT | `/times/{id}` | `time, days[], dose_text, insulin_units, meal, start_date, end_date` → `Schedule` |
| PATCH | `/times/{id}/toggle` | → `Schedule` |
| DELETE | `/times/{id}` | 204 |

### Boxes
| Method | Path | Notes |
|---|---|---|
| GET | `/boxes` | `[Box]` |
| GET | `/boxes/{id}` | `Box` |
| GET | `/meta/timezones` | `[ { offset_min: 360, label: "UTC+06:00 · Bangladesh (Dhaka)" } ]` |
| PUT | `/boxes/{id}` | all settings fields (`tz_offset_min, snooze_minutes, missed_after_minutes, sync_interval_sec, buzzer_enabled, temp_monitor, temp_min, temp_max`) + `slot_labels` as a list (first = compartment 1, `""` = default name) → `Box` |
| PATCH | `/boxes/{id}/assign` | `member_id` → `Box`. Member already has a box → 422 `errors.member_id` |
| PATCH | `/boxes/{id}/unassign` | owner only → `Box` |
| POST | `/boxes/{id}/test` | → `Box` (`test_pending: true`) |

### History
`GET /history?member=&from=YYYY-MM-DD&to=YYYY-MM-DD&status=&page=` (default last 7 days, status `confirmed|missed|snoozed|pending` like the website; 25 per page; only doses that already happened) →
`{ summary: { taken, missed, snoozed, pending, open, on_time_percent, total }, filters: { member, from, to, status }, data: [Dose], meta }`
(`open` = snoozed + pending; `on_time_percent` = taken / (taken + missed), null when both are 0. Another family's `member` → 422 `errors.member`.)

`GET /history/export?…same` → `text/csv` file (same as the website).

### Diabetes
| Method | Path | Response |
|---|---|---|
| GET | `/diabetes` | `[ { member: Member, latest: GlucoseReading|null } ]` (diabetic members only) |
| GET | `/diabetes/{member}` | `{ member, today_text, latest, stats: Stats (last 7 days), doses: { insulin: [Dose], other: [Dose] }, storage: Storage|null, disclaimer }`. A general (non-diabetic) member → 404, another family → 403 |
| GET | `/diabetes/{member}/glucose?days=7|14|30&page=` | `{ days, stats: Stats, chart: [ { local: "2026-11-27T07:30", value, level } ], target: { low, high }, data: [GlucoseReading], meta }` |
| GET | `/diabetes/{member}/glucose/export?days=` | CSV |
| POST | `/diabetes/{member}/glucose` | `value_mgdl, context, measured_at ("YYYY-MM-DD HH:MM" local), note` → 201 `{ reading, safety_note: string|null }` |
| PUT | `/glucose/{id}` | same → `{ reading, safety_note }` |
| DELETE | `/glucose/{id}` | 204 |
| GET | `/diabetes/{member}/insulin` | `[Medicine]` (insulin only) |

`Stats = { average, in_range_percent, count, lowest, highest, low_count, high_count }` (nulls when no readings)
`Storage = { box: BoxBrief, monitor: bool, temp_c, temp_min, temp_max, temperature: {state,label,tone}, help: "…" }`

### Family logins (owner only, others 403)
| Method | Path | Response |
|---|---|---|
| GET | `/logins` | `[Login]` |
| POST | `/logins` | `name, email, password?, member_id?` → 201 `{ login, temporary_password, message }`. `member_id` empty = whole-family login; a member of the own family = member login (another family's member → 422 `errors.member_id`) |
| PATCH | `/logins/{id}/toggle` | `Login` (switching off deletes their tokens) |
| POST | `/logins/{id}/reset-password` | `{ login, temporary_password, message }` (deletes their tokens) |

---

## Member logins — added in Phase 18

A member login is a `family_user` with `user.member_id` set (see `/me`, `/auth/login`). It sees and manages **only that member**:
- Lists (`/board`, `/members`, `/medicines`, `/boxes`, `/history`, `/diabetes`) contain only that member / its box.
- Every route for another member, its medicines, times, box, glucose, history (`?member=`), compartments, form options or prescription scan → **403**.
- Allowed for the own member: medicines and times (all actions), box settings and test, glucose, `PUT /members/{own id}` (box is kept as is; `device_id` is ignored).
- Not allowed (403): `POST /members`, `DELETE /members/{id}`, `GET /members/form-options` without `member`, all `/logins` routes, `PATCH /boxes/{id}/assign` and `/unassign`.
- Push alerts reach a member login only for its own member / box.
- When the owner deletes the member, its member logins are switched off (their app tokens stop working).

The app should hide add/remove member, family logins and give/take box for a member login. Company logins (super admin, admin) can never use this API.

## Language (Bangla / English)  — added in Phase 15

- The app sends `Accept-Language: bn` or `Accept-Language: en` on every request (default `en` when missing or anything else).
- With `bn`, **every human-readable text** in API responses is Bangla: `message` (also errors 401/403/404/422/429 and every `errors.*` text), `Status.label`, temperature / glucose level labels, `signal`, `days_label`, `slot_label` **default** names (a name the family typed stays as typed), board `today_text` + alert `message`, `summary` of the wizard, diabetes `disclaimer`, storage `help`, `safety_note`, `today_text`, login `message` (ready-to-send text), timezone `label`s, form-option labels are NOT changed (they are codes). Numbers inside these Bangla texts use Bangla digits (০১২৩৪৫৬৭৮৯).
- **Data fields never change:** codes (`key`, `tone`, `status`, `kind`, `meal`, `context`, `type`, `relation`…), ids, `time`, `local_time`, `local_date`, ISO timestamps, numbers stay ASCII / English codes in both languages.
- CSV exports: column headers follow the language; data rows unchanged.

## Push notifications — added in Phase 16

The app registers its Firebase Cloud Messaging (FCM) token after login. Every active login of the family gets the alerts.

| Method | Path | Body | Response |
|---|---|---|---|
| POST | `/push-tokens` | `token` (FCM registration token, ≤ 4096 chars), `platform` (`android`), `locale` (`bn` \| `en`) | 204. Same token again = update (locale, owner, last used). A token is tied to the API login token that registered it: logout / password change / switch-off removes it too |
| DELETE | `/push-tokens` | `token` | 204 (also when unknown) |

Allowed while `must_change_password` is true? **No** (403 like other endpoints) — the app registers after the password is changed.

### What is pushed (server job `smartmms:push-alerts`, every minute)

| `data.type` | When | Once per |
|---|---|---|
| `missed` | A dose became `missed` (box or server sweep) within the last 6 hours **and** was due within the last 24 hours (a box that reports old doses days later sends no alert) | dose (several missed doses of one member in the same run = one notification) |
| `temperature` | A box reports `temp_alarm = true` | alarm episode (again only after the alarm cleared) |
| `offline` | A box assigned to a member has not checked in for 60 minutes (and had connected before) | offline episode (again only after it came back online) |
| `due` | A dose became due (within the last 15 minutes, status still `pending`, medicine and time switched on) | dose (doses of one member due in the same minute = one push) |
| `resolved` | A dose that was announced with `due` was closed on the box, on another phone, on the website or by the server sweep | dose (grouped per member) |

Message (FCM HTTP v1): `notification: { title, body }` in the token's `locale`, Android `priority: high`, channel id `smartmms_alerts`, and
`data: { type, member_id, device_id?, dose_id?, route }` where `route` is the app page to open: `/home` (missed, offline, due) or `/boxes` (temperature). All `data` values are strings. `member_id` is `""` for a temperature alarm of a box that is not given to a member; `device_id` is also sent for a missed dose when the member has a box.

`due` and `resolved` are **data-only** pushes (no `notification` part), so the app can show the reminder with the family's own sound and Taken / Missed buttons, and clear it again. Android `priority: high`, `ttl: 900s`. `data`: `type`, `member_id`, `dose_ids` (comma-separated dose ids), `route` (`/home`), and for `due` also `title` and `body` already in the phone's language (`body` has one line per dose).

Examples (en / bn):
- due: "Rahim: time for medicine" — "Metformin 500 mg – 1 tablet (compartment 1) at 08:00."
- missed: "Missed dose" / "ওষুধ খাওয়া হয়নি" — "Karim did not take Metformin 500 mg at 08:00 (compartment 1)." / "করিম ০৮:০০-এর Metformin 500 mg খাননি (খোপ ১)।"
- temperature: "Storage temperature alarm" / "তাপমাত্রা সতর্কতা" — "Karim's box: 12.5 °C, safe range 2–8 °C."
- offline: "Box is offline" / "বক্স অফলাইন" — "Karim's box has not connected for 1 hour. Reminders may not reach it."

---

## Prescription scan — added in Phase 17

`POST /members/{member}/prescription-scan` — `multipart/form-data` with `photo` (JPEG / PNG / WebP, ≤ 10 MB; the app sends ≤ 1600 px JPEG). Throttled (20 per hour per login by default). Only a member of the caller's own family (403 otherwise). **Nothing is saved**: the result fills the app's review screen; medicines are added afterwards with `POST /medicines`.

200 →
```jsonc
{ "medicines": [ {
    "name": "Napa", "strength": "500 mg",
    "form": "tablet",            // tablet|capsule|syrup|suspension|injection|insulin|drops|inhaler|cream|powder|other
    "insulin_type": "not_insulin", // rapid|short|intermediate|long|mixed|unknown|not_insulin
    "doses": [ { "time": "morning", "amount": "1", "unit": "tablet" }, { "time": "night", "amount": "½", "unit": "tablet" } ],
                                 // time: morning|noon|evening|night (in that order, each at most once)
                                 // unit: tablet|capsule|ml|teaspoon|units|drops|puffs|sachet|other
    "meal": "after_meal",        // any|before_meal|after_meal
    "duration_days": 7,          // 0 = not written
    "ongoing": false,            // "চলবে" / continue
    "confidence": "high",        // high|medium|low (low = show "check this")
    "raw_text": "Tab. Napa 500mg 1+0+1 খাবার পরে ৭ দিন",
    "note": ""                   // short English remark from the reader, may be empty
  } ],
  "suggested_slots": { "morning": 1, "noon": 2, "evening": 3, "night": 4 },  // {} when the member has no box
  "warnings": [ "Check every medicine against the prescription before adding. …" ] }   // translated
```

Errors (all with `message` translated and `suggested_slots`, so the app can still offer typing next to the photo):

| HTTP | `code` | When |
|---|---|---|
| 503 | `scan_not_configured` | No AI key on the server → app opens the review screen in manual mode |
| 502 | `scan_failed` | Reader busy / failed |
| 422 | `not_a_prescription` | The photo is not a prescription |
| 422 | (validation, `errors.photo`) | Missing / wrong type / too large |
| 429 | | Too many scans |

---

## Member login created together with the member — added with Phase 18b

`POST /members` and `PUT /members/{id}` accept two more optional fields so the owner can give a person their own login in the same form:

| Field | Meaning |
|---|---|
| `login_email` | Email for this member's own login (unique among all logins). Empty / missing = no login. |
| `login_password` | Optional temporary password (min 8). Missing = one is generated. |

- Only the **family owner** may send them (anyone else: 403). The login is a member login for exactly this member (sees and manages only this member); its name is the member's name. The person must choose their own password at the first login (existing rule).
- `PUT` creates the login only when the member has no login yet; if they already have one → 422 `errors.login_email`.
- When a login was created, the member JSON in the response has one extra key:
  `"new_login": { "login": Login, "temporary_password": "…", "message": "ready-to-send text" }` — shown **once**.
- Every `Member` JSON gets `"login": { "id", "email", "active", "must_change_password" } | null` — the member's own login (null = none). Sent only to the owner (and to other family logins as null); a member login always gets `null`.
- Validation errors use the field names above (`errors.login_email`, `errors.login_password`). If the member data is invalid nothing is created (member and login are saved together or not at all).

---

## Upcoming doses (local reminders)

`GET /doses/upcoming?hours=48` — the open doses of the next hours, so the phone can schedule its **own** "time for medicine" notifications and fill the home-screen widget without Firebase or internet at dose time.

- `hours`: default 48, minimum 1, maximum 72 (out of range is clamped, not an error).
- Doses: status `pending` or `snoozed`, `scheduled_for` between **now − 3 h** and **now + hours**, only enabled dose times of active medicines of your family; a member login sees only its own member; another family never. Ordered by `scheduled_for`, then `id`. Company logins → 403, no token → 401.
- Each entry is the normal `Dose` object (same as `/board`); texts follow `Accept-Language`, codes and times stay ASCII.
- The server makes dose rows for **today and tomorrow (box local days)** every hour, so the far end of a 48–72 h window can be missing; ask again whenever the app opens (and after a push).
- Taken / missed doses are not listed: after the phone confirms a dose (or sees it closed on the box) it must cancel the local notification for that `id`.

```jsonc
{ "now": "2026-11-25T20:30:00Z",
  "doses": [ {
    "id": 10, "schedule_id": 4,
    "member": { "id": 2, "name": "Rahim", "color": "#006699" },
    "medicine": { "id": 1, "name": "Napa", "strength": "500 mg", "kind": "oral" },
    "slot": 1, "slot_label": "Morning", "dose_text": "1 tablet", "insulin_units": null, "insulin_type": null,
    "meal": "any",
    "scheduled_for": "2026-11-25T21:00:00Z", "local_date": "2026-11-26", "local_time": "03:00",
    "status": { "key": "pending", "label": "Waiting", "tone": "gray" },
    "confirmed_at": null, "confirmed_local_time": null, "snooze_count": 0 } ] }
```
