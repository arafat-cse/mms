# SmartMMS — Build Plan (Phased)

Smart Medicine Management System for ESP32 IoT medicine boxes.
Stack: Laravel 11, PHP 8.2+, MySQL, Blade only. Tailwind + Chart.js via CDN, vanilla JS. No Node/npm. Hand-written session auth (no Breeze/Jetstream).
Colours: primary `#003366`, secondary `#006699`. Status: green ok, amber warning, red problem.
Time: store UTC, show in box timezone (default Asia/Dhaka = 360 min).

## Working rules (agreed with the product owner)
1. Build one phase at a time. **From Phase 7 on the product owner asked to run ALL remaining phases without waiting for "next":** finish a phase, test it, update this file, then start the next one by myself. One final report at the end.
2. **If, while working on a task, something turns out to be important or necessary, implement it right there** (do not wait to be asked) **and record it in "Extras added beyond the spec" below**, with the reason.
3. After every phase: tests green, code style (`vendor/bin/pint`), this file updated (phase marked ✅ + "what was actually built").
4. Anything the spec left open: pick the simplest working option and note it in "Decisions" at the bottom.

## Extras added beyond the spec (important things found while building)
| Phase | Extra | Why |
|---|---|---|
| 1 | Deleting a member bumps the box's `schedule_version` (`MemberObserver`) | The database nulls `devices.member_id` without model events; the box would keep old schedules |
| 1 | A box's member must belong to the box's family; moving a box to another family clears its member | Stops cross-family data mix-ups |
| 2 | Same neutral error "Wrong email or password." on both login pages for unknown email, wrong password and wrong page | Nobody can discover which accounts exist, or that an admin login exists |
| 2 | `EnsureActiveUser`: switching off a login or a family logs people out on their next click | Deactivation must work at once, not at next login |
| 2 | Policies refuse the super admin on all family data; boxes without a family are invisible to families | Company privacy rule; stock boxes are not customer data |
| 2 | Sidebar items appear only when their route exists | Menu grows by itself, no dead links while building |
| 3 | A box can only change dose logs of schedules of ITS member | A stolen/own token must not touch other families |
| 3 | `throttle` runs before token check; API errors are always JSON (even without `Accept` header); validation is lenient; events with unknown `type` are acknowledged but not stored | Brute-force protection; firmware never gets a redirect page or is locked out by one odd field |
| 3 | `name`/`dose` cut with `mb_strcut` (bytes, never splits a UTF-8 character); `test` command cleared with a conditional UPDATE | Safe for firmware buffers (Bangla names); two overlapping syncs cannot both receive the command |
| 3 | Same `uid` twice never double-counts a snooze; scheduled time floored to the minute | Idempotent sync; matches rows made by `doses:generate` |
| 4 | A dose time earlier than the schedule's `updated_at` is not generated | A schedule saved at 14:00 must not create a fake "missed" 08:00 dose |
| 4 | Dose logic lives in services (`DoseLogGenerator`, `DoseSweeper`) | Phase 7 can generate right after saving a schedule |
| 4 | Inactive families and members without a box get no dose rows | No fake "missed" doses for blocked boxes |
| 5 | Admin sees dose COUNTS only; the activity log hides medicine/schedule/member details | Privacy rule from the spec, enforced in the view layer and tested |
| 5 | Reset owner password also deletes their open sessions | Old password holder must be thrown out immediately |
| 5 | Token shown once, then handed to the setup sheet for exactly one more page | Spec: "ONCE", but the sheet must still be printable right after creation |
| 5 | Approving an account request locks the row and ignores a second click ("already handled") | Double click must not create two families |
| 5 | Temp passwords have no look-alike characters; ready-to-send message with Copy button; reject message for the customer | Passwords are read out over the phone |
| 5 | `WEBSITE_ADDRESS` + `DISPLAY_TIMEZONE` settings | Box needs the PC LAN address (not `localhost`); times shown in Dhaka time |
| 5B | Honeypot + `throttle:5,10` + duplicate checks on the public form; bots get a normal thank-you page | Public form is open to spam; must not reveal which emails have accounts to bots |
| 5B | Thanks page only right after sending | No stale "thank you" pages, no direct links |
| 5B | Customer text always escaped, tested with `<script>` | Public input is shown to the admin; stored XSS would hit the company |
| 5B | Support contacts, company name on every public page come from `.env` | One place to change; no numbers hard-coded in views |
| 6 | Changing a schedule's time / days / dates / enabled, or switching a medicine off, deletes its OPEN doses (pending/snoozed); finished ones stay | Otherwise the old open dose is turned into a false "missed" by the sweeper (08:00 → 09:00 would raise a fake missed alert at 08:35) |
| 6 | Board hides open doses of switched-off schedules; "Due now" label for pending doses whose time has passed | Plain-language status for non-technical users; no ghost doses |
| 6 | Board reloads itself every minute | Family sees confirmations without pressing refresh |
| 6 | Whole member save is one DB transaction (member + box); a refused box change rolls back the member change | A relative must not half-save changes they are not allowed to make |
| 6 | The family of a new member comes from the login, never from the form | Stops a crafted request from adding members to another family |
| 6 | Hide the "Diabetes" menu heading until its page exists | No empty heading in the sidebar |
| 7 | Slot rule is checked twice: in the form (friendly message) and again inside the transaction under a row lock | Two relatives saving at once must not both get compartment 2 |
| 7 | `insulin_units` is ignored (not validated) when the medicine is a tablet | A leftover value in the hidden insulin field produced a confusing error on a field the user cannot see |
| 7 | Wizard shows every step at once after a server error; the grid inputs of other members are disabled so a stale compartment is never sent | No hidden errors; no wrong-member compartment |
| 7 | Switch-off keeps history; Delete says it removes history and has a confirm dialog | Delete cascades dose history (decided in Phase 1) |
| 7 | The wizard is a plain form without JavaScript fallback problems: all steps are in the page, JS only hides/shows them | If the script fails the whole form still works |
| 8 | CSV cells that start with `= + - @` are prefixed with `'`; file starts with a UTF-8 byte-order mark | A medicine or member name like `=HYPERLINK(...)` would run as a formula in Excel; Bangla names must display correctly |
| 8 | Disabling a relative's login also deletes their sessions; "New temporary password" ends their sessions | The person must be thrown out immediately, not at the next click |
| 8 | History only shows doses that already happened; each member's days use their own box timezone; range capped at 366 days | Upcoming doses are not history; correct local days; page and CSV stay fast |
| 8 | "Missed after" must be longer than snooze; temperature highest > lowest; timezone chosen from a list | Settings that make no sense would confuse the box |
| 8 | The family can give a free box to a member from the Boxes page too (not only from Members) | Natural place to look when a box shows "not given to anyone" |
| 9 | A calm safety note after a reading below 54 or above 400 mg/dL ("far outside the usual range. If the person feels unwell, call their doctor or the emergency number") — no dose advice | A typing slip or a real emergency must not pass silently; still respects "not a medical device" |
| 9 | Readings more than 5 minutes in the future are refused; a reading timestamped in the future never counts as "latest" | Wrong phone clock / date typo must not hide the real latest value |
| 9 | Glucose pages check the policy before validating | Another family's member is a clean 403, not a form error |
| 9 | CSV of glucose uses the same formula guard and BOM as the History CSV | Notes are free text |
| 13 | Every app token stores a fingerprint (HMAC of the password hash); a token made before a password change/reset is refused with 401 `password_changed` and deleted | A new password (website, owner reset, company reset) must end old phone logins without changing any website code |
| 13 | Switched-off login or family → 401 `account_disabled` and all that user's tokens are deleted at the next app request; switching a relative off / new temp password from the app deletes their tokens at once | Same "thrown out at once" rule as the website sessions |
| 13 | A company (super admin) token or login is refused (login gives the neutral "Wrong email or password.") | Admin stays on the website; no hint that an admin exists |
| 13 | API requests extend the website form requests and only rename fields (`meal`→`meal_relation`, `notes`→`instructions`, `type`→`diabetic`, `slot_labels` list renumbered from 1); errors come back under the API names | Same rules and texts as the website, zero changes to website code |
| 13 | v1 404s are always `{"message":"Not found."}` | The default text would show internal model class names |
| 15 | Bangla is added on the way out (API response post-processing, `Support\Bangla`), not inside the website services | Website logic must not change; English answers stay byte-identical (all earlier API tests unchanged) |
| 15 | Names, medicine names, e-mail, passwords and URLs inside Bangla sentences are kept as typed; only the sentence's own numbers get Bangla digits | "করিম ০৮:০০-এর Metformin 500 mg" — a medicine strength must never change |
| 15 | Bangla default compartment names sent back by the app ("সকাল") are stored as the English default | Otherwise the website would show Bangla names the family never typed, and the box settings would drift |
| 15 | The language middleware sits before `auth` and `throttle` in the priority list | "Unauthenticated." / "Too Many Attempts." must be Bangla too |
| 16 | A phone token belongs to the app login that registered it (FK cascade) and alerts also check the password fingerprint | Logged-out, switched-off or password-changed phones never get a family's medical alerts |
| 16 | Missed doses only if they became missed in the last 6 h; every alert is claimed in `push_alerts_sent` before sending (also for switched-off families) | No flood after a deploy or when a family is switched on again; a crash never sends twice |
| 16 | FCM without an extra package (RS256 JWT with openssl, OAuth token cached 50 min); dead phone tokens (404 / UNREGISTERED) are deleted | Fewer dependencies on Laravel 11; no endless sending to removed apps |

## Gotchas found while building
- **Blade:** never mix inline `@php($x = ...)` with an `@php ... @endphp` block in the same file, Blade swallows the text between them and the page crashes. Use blocks only.
- Tests turn CSRF off; a real server rejects POSTs without a token (419). Verified with curl.
- `Carbon::setTestNow()` is cleared by `travelBack()`; do not mix them in one test.
- Do not switch `session.driver` in the middle of an HTTP test; test the service directly.
- Headless Chromium (snap) can only write screenshots inside `~/snap/chromium/common/`; pass `--no-sandbox --virtual-time-budget=6000` so the Tailwind CDN script has time to load. Use it for a quick visual check of any page.
- A namespace segment called `Public` is risky (PHP keyword); the public site controllers live in `Site`.
- **Blade components: a prop called `slot` clashes with the reserved `$slot`** and crashes the page (500). The compartment chip uses `number`.
- **A crashed page can fool `assertSee`:** the debug error page contains the source code and many strings, so a test can pass while the page is broken. Feature tests that read a page must call `->assertOk()` first (the board test helper does).
- Screenshots of logged-in pages: log in with curl, then a tiny local proxy adds the session cookie so headless Chromium can open them (used in Phase 6).
- **Browser test harness (used in Phase 7):** a test page loads the real page in an iframe, clicks like a person and POSTs its PASS/FAIL list to the proxy, which writes it to a file (`--dump-dom` and screenshots hang or print nothing on pages that finish with a network request). Pitfalls hit: (1) the proxy must forward the original `Host` header, otherwise Laravel builds form actions with the backend port and the browser bypasses the proxy (419); (2) the proxy must NOT follow redirects itself (it would call itself and deadlock) and should be threaded; (3) kill servers by port (`fuser -k PORT/tcp`), `pkill -f` kills your own shell.
- `Route::has()` + sidebar: a menu item shows up as soon as its route exists; heading text around optional groups must be guarded too.

## URL map (UPDATED)
| Area | URL | Who |
|---|---|---|
| Public website (landing) | `/` | everyone |
| How it works | `/how-it-works` | everyone |
| Why a family needs it | `/why-smartmms` | everyone |
| Human support | `/support` | everyone |
| FAQ | `/faq` | everyone |
| Request an account | `/request-account` | everyone (no password, no login created) |
| **Family / user login** | `/login` | `family_owner`, `family_user` |
| **Company admin login** | `/login/system/admin` | `super_admin` only (not linked anywhere public) |
| Company admin area | `/admin/*` | `super_admin` |
| Family area | `/dashboard`, `/members`, `/medicines`, `/boxes`, `/history`, `/diabetes`, ... | family roles |
| Device API | `POST /api/device/sync` | ESP32 box |

## Customer onboarding (UPDATED — two paths, both end at admin)
1. **Path A — Family requests, admin approves:** family fills `/request-account` (family name, contact person, email, phone, address, number of members, message). It is only a REQUEST (status `pending`). No login is created. Admin reviews in `/admin/requests` → **Approve** (creates family + owner login with temp password, shown once, `must_change_password=true`) or **Reject** (with reason).
2. **Path B — Admin opens account directly:** admin creates family + owner login from `/admin/families/create` (customer called/visited the company).
3. Admin then assigns boxes → prints setup sheet → hands box + sheet to the family. Family logs in at `/login`.

## Progress
| Phase | Status |
|---|---|
| 0 Setup | ✅ done |
| 1 DB, models, observers | ✅ done |
| 2 Auth, middleware, policies, layout | ✅ done |
| 3 Device API | ✅ done |
| 4 Scheduler commands | ✅ done |
| 5 Company admin area | ✅ done |
| 5B Public website + account request | ✅ done |
| 6 Family board + members | ✅ done |
| 7 Medicine wizard + schedules | ✅ done |
| 8 Boxes, history, logins, profile | ✅ done |
| 9 Diabetes section | ✅ done |
| 10 Seeders | ✅ done |
| 11 Tests | ✅ done |
| 12 README + final check | ✅ done |
| 13 Mobile API `/api/v1` (for the Flutter app) | ✅ done |
| 14 Android app (Flutter, `../app-mms`) | ✅ done |
| 15 Bangla / English API texts | ✅ done |
| 16 Push alerts (FCM) | ✅ done |
| 17 Prescription scan in the app (photo → medicines → check → add) | ✅ done |
| 18 Roles: superadmin / admin / family owner / member login | 🔄 in progress |

Delivery order (per spec): setup → .env → migrations → models+observers → middleware → controllers → routes → console+scheduler → views → seeders → tests → README.

---

## Phase 0 — Project setup  ✅ COMPLETE
- [x] Laravel 11.57 skeleton installed in project root (`composer create-project laravel/laravel:^11.0`)
- [x] `routes/api.php` created and registered in `bootstrap/app.php` (`api:` routing). Did NOT use `install:api` (it pulls Sanctum, not needed — device uses own token middleware)
- [x] `.env.example` + `.env`: MySQL (`DB_DATABASE=smartmms`, root, empty password — EDIT to your MySQL login), `APP_NAME=SmartMMS`, `APP_TIMEZONE=UTC`, `SESSION_DRIVER=database`, `QUEUE_CONNECTION=sync`, company/support keys (`COMPANY_NAME`, `SUPPORT_PHONE`, `SUPPORT_WHATSAPP`, `SUPPORT_EMAIL`, `SUPPORT_HOURS`)
- [x] Timezone UTC (default `config/app.php` reads `APP_TIMEZONE`)
- [x] Node/Vite files removed (`package.json`, `vite.config.js`, `postcss.config.js`, `tailwind.config.js`, `resources/css`, `resources/js`)
- [x] `phpunit.xml`: tests run on SQLite in-memory (no MySQL needed to run tests)
- [ ] Middleware aliases → moved to Phase 2 (middleware does not exist yet)
- [ ] Custom 403 / 404 / 419 Blade error pages → moved to Phase 2 (needs layout)

**Done when:** `php artisan serve` boots, `/api/*` route file loads. ✔ verified.

---

## Phase 1 — Database, models, observers  ✅ COMPLETE
**Migrations** (in dependency order):
1. `families`
2. `users` (add `role`, `family_id`, `active`, `must_change_password`)
3. `members`
4. `devices` (unique `serial`, unique `member_id`, `token_hash` char(64) unique, all config columns)
5. `medicines`
6. `schedules`
7. `dose_logs` (unique `schedule_id`+`scheduled_for`)
8. `device_events` (unique `uid`, `schedule_id` no FK)
9. `glucose_readings`
10. `activity_logs`
11. `registration_requests` (id, family_name, contact_name, email, phone, address nullable, member_count tinyint nullable, message text nullable, status enum(pending,approved,rejected) default pending, reject_reason nullable, reviewed_by nullable user_id, reviewed_at nullable, family_id nullable (set on approval), ip nullable, timestamps)

**Models** with relations + casts: `Family`, `User`, `Member`, `Device`, `Medicine`, `Schedule`, `DoseLog`, `DeviceEvent`, `GlucoseReading`, `ActivityLog`, `RegistrationRequest`.
- `Device::isOnline()` → `last_seen_at` within 3 × `sync_interval_sec`
- `Schedule` helpers: `days_mask` ↔ array of weekdays (bit0 = Sunday … bit6 = Saturday)
- `Device` validation rule: member must belong to device's family
- Token helpers: `Device::generatePlainToken()` (40 random chars), `hashToken()` = sha256

**Observers** (register in `AppServiceProvider`):
- `ScheduleObserver`, `MedicineObserver` → bump `schedule_version` of member's device on create/update/delete
- `DeviceObserver` → bump on settings change or (re)assignment (old + new device/member)
- Use `saveQuietly` / `increment` inside observers to avoid recursion

**Done when:** `php artisan migrate:fresh` clean; editing a schedule increments device `schedule_version`. ✔ verified (19 tests, 64 assertions green; `migrate:fresh` clean on SQLite).

### Phase 1 — what was actually built
**Migrations** (`database/migrations/2026_11_25_1000NN_*`): 11 files. `users` is changed by an ALTER migration (`add_smartmms_columns_to_users_table`) because `families` must exist first; Laravel default users/cache/jobs migrations untouched.
- FK rules: `users.family_id`, `members`, `medicines`, `schedules`, `dose_logs`, `glucose_readings`, `device_events` → CASCADE on delete. `devices.family_id/member_id`, `glucose_readings.entered_by`, `activity_logs.*`, `registration_requests.reviewed_by/family_id` → SET NULL. `device_events.schedule_id` has NO FK (per spec).
- Deleting a schedule/medicine CASCADES its `dose_logs` (history gone). UI in Phase 7 must push users to "disable" and warn on delete.
- "Slot unique among a member's ACTIVE medicines" is NOT a DB constraint (partial unique indexes not portable) — enforced in Form Request inside a transaction (Phase 7).
- `devices.member_id` UNIQUE → one box per member.

**Models** (`app/Models`): `User` (role constants, `isSuperAdmin/isFamilyOwner/isFamilyUser/isFamilyMember`), `Family` (`owner()`, `hasDiabeticMember()`), `Member` (`familyIdOf()`), `Device`, `Medicine`, `Schedule`, `DoseLog`, `DeviceEvent`, `GlucoseReading`, `ActivityLog`, `RegistrationRequest`.
- `Device`: `hashToken()`, `generatePlainToken()`, `issueToken()` (sets hash, returns plain), `findByPlainToken()`, `suggestSerial()` (SMMS-0001…), `isOnline()` (3 × sync interval), `lastSeenText()`, `localTimezone()/toLocal()/localNow()`, `bumpForMember()`, `SETTING_COLUMNS`. `token_hash` hidden from serialization.
- `Schedule`: `maskFromDays()`, `days()`, `runsOnWeekday()`, `daysLabel()`, `timeHm()`, `appliesOnLocalDate()` (mask + start/end; used by Phase 4).
- `GlucoseReading::levelFor()` → low / in_range / high.
- `ActivityLog::record($action, $details, $familyId)` — takes acting user from `Auth` (null in console/API).

**Observers** (`app/Observers`, registered in `AppServiceProvider`):
- `ScheduleObserver`, `MedicineObserver`: created/updated/deleted → bump `schedule_version` of the member's device (and old member's device if `member_id` changed) + activity log.
- `DeviceObserver`: `saving` → member must belong to device family (throws `InvalidArgumentException`); changing family clears member. `updated` → bump if any of `Device::SETTING_COLUMNS` changed (status columns like `last_seen_at`, `temp` do NOT bump, so device sync does not loop); logs `device.created`, `device.assigned`, `device.token_regenerated`.
- `MemberObserver`: `deleting` → bump device (DB later nulls `member_id` without events) ; logs `member.deleted`.
- `FamilyObserver` (`family.created`), `UserObserver` (`login.created`, skips super_admin).
- Version bump uses query-builder `increment` (no model events → no recursion).

**Factories**: User (`superAdmin()`, `owner()`, `familyUser()`, `mustChangePassword()`), Family (`inactive()`), Member (`diabetic()`), Device (`withToken()`, `forMember()`, `online()`), Medicine (`insulin()`, `inSlot()`), Schedule (`at()`, `insulin()`), DoseLog, DeviceEvent, GlucoseReading, RegistrationRequest (`rejected()`).

**Test**: `tests/Feature/ModelsAndObserversTest.php` — 19 tests (tables, version bumps, member/family rule, one-box-per-member, token hashing, serial suggestion, online status, timezone, days mask, glucose level, activity logs).

**Code style**: `vendor/bin/pint app database tests routes` applied (Laravel preset, PSR-12 compatible).

**Note for you:** MySQL is running but `root` needs a password here. Before `php artisan migrate --seed` on MySQL: create DB `smartmms` and set `DB_USERNAME` / `DB_PASSWORD` in `.env`.


---

## Phase 2 — Auth, middleware, policies, layout shell  ✅ COMPLETE
**Auth (hand-written) — two separate login pages (UPDATED):**
- `Auth\FamilyLoginController` → `GET/POST /login` (family_owner, family_user). A `super_admin` trying here gets a neutral "Wrong email or password" (do not reveal admin exists).
- `Auth\AdminLoginController` → `GET/POST /login/system/admin` (super_admin only). Different layout (dark/primary header, "Company login"). Family users get the same neutral error. No link to this page from the public site.
- Shared: throttle via `RateLimiter` (per email+IP, separate buckets per login page), session regenerate, `POST /logout` (admin → back to `/login/system/admin`, family → `/login`).
- Unauthenticated redirect: `/admin/*` → `/login/system/admin`; everything else → `/login` (set in `bootstrap/app.php` `redirectGuestsTo` closure checking path).
- Already-logged-in visiting a login page → redirect to own home (`/admin` or `/dashboard`).
- `PasswordController` (change password, forced first-login; works for both roles).
**Middleware:**
- `EnsureRole` (`role:super_admin`, `role:family_owner,family_user`)
- `EnsureActiveUser` (inactive user or inactive family → logout with message)
- `ForcePasswordChange` (redirect to change-password when `must_change_password`)
- `DeviceTokenAuth` (`device.token`: header `X-Device-Token`, sha256 lookup → 401 `invalid_token`; inactive family → 403 `family_inactive`)
**Policies / scoping:** `MemberPolicy`, `DevicePolicy`, `MedicinePolicy`, `SchedulePolicy`, `GlucosePolicy`, `FamilyLoginPolicy`. Every family query scoped by `family_id`. Cross-family access → 403 page.
- `family_user` cannot: manage logins, delete members, unassign boxes.
- `super_admin` blocked from family area; sees only device/dose summary counts.
**Layout:** `layouts/app.blade.php` (family) + `layouts/admin.blade.php` — Tailwind CDN, collapsible sidebar, mobile-first, flash messages, status chip components (`x-chip`), colour tokens in Tailwind config.

**Done when:** `/login` works for family roles only, `/login/system/admin` works for super_admin only, forced password change works, wrong-family URL gives 403, guest redirects go to the right login page. ✔ verified (59 tests green in total).

### Phase 2 — what was actually built
**Routes** (`routes/web.php`): `/` (public stub `welcome`, replaced in 5B), `GET|POST /login`, `GET|POST /login/system/admin`, `POST /logout`, `GET|PUT /password/change`, `GET /admin` (stub dashboard), `GET /dashboard` (stub board). Route groups: `guest` → login pages; `auth` → `active` → password pages; then `must.change.password` → `role:super_admin` (`/admin/*`) and `role:family_owner,family_user` (family area). **Later phases add their routes inside these groups.**

**Middleware** (aliases in `bootstrap/app.php`): `role`, `active`, `must.change.password`, `device.token`.
- `device.token` is ready (401 `invalid_token`, 403 `family_inactive`; device on request as `$request->attributes->get('device')`). Box with no family is accepted (unassigned stock box).
- `redirectGuestsTo`: `/admin*` → admin login, else `/login`. `redirectUsersTo`: `User::homeUrl()`.

**Auth** (`app/Http/Controllers/Auth`): `BaseLoginController` (shared logic) + `FamilyLoginController` (owner/user) + `AdminLoginController` (super_admin). Same neutral message "Wrong email or password." for unknown email, wrong password and wrong login page. Throttle: 5 wrong tries / 60 s per page+email+IP (separate buckets per page). Email lowercased + trimmed. Session regenerated on login/logout/password change. Inactive login or inactive family → specific "switched off" message (only after correct password) and existing sessions are logged out on next request. `PasswordController` asks for current password; works for both roles; clears `must_change_password`.

**Policies** (`app/Policies`): `MemberPolicy` (delete = owner only), `DevicePolicy` (`assign`, `test`, `unassign` = owner only), `MedicinePolicy`, `SchedulePolicy`, `GlucoseReadingPolicy` (`create` takes the member: `authorize('create', [GlucoseReading::class, $member])`), `FamilyLoginPolicy` (registered for `User` in `AppServiceProvider`; owner only, only `family_user` of same family, never self). Trait `ChecksFamily`: `before()` refuses super_admin on everything → company can never read medical data. Unassigned inventory boxes (no family) are invisible to families.
- Controllers in later phases MUST call `$this->authorize()` / `can:` middleware AND scope list queries with `where('family_id', $user->family_id)`.

**Views**: `layouts/base` (Tailwind CDN + brand colours `bg-brand` #003366, `bg-brand-light` #006699), `layouts/shell` (collapsible sidebar: slide-in on mobile, collapse on desktop remembered in localStorage), `layouts/app` (family nav), `layouts/admin` (dark nav), `layouts/guest` (login card), `partials/flash` (success/status/warning/error), `partials/nav-link`, `components/chip` (`<x-chip tone="green|amber|red|blue|brand|gray">`), login pages, change-password page, error pages 403/404/419/429/500/503 (friendly, big buttons, support phone from `config/smartmms.php`).
- **Menu items appear only when their route exists** (`Route::has`). Names later phases must use: family → `medicines.create`, `members.index`, `medicines.index`, `boxes.index`, `history.index`, `diabetes.index`, `logins.index`; admin → `admin.requests.index`, `admin.families.index`, `admin.devices.index`, `admin.activity.index`. Phase 8 adds `profile.edit` (name + password) and swaps the "Change password" menu item.
- Layout sections for new pages: `@extends('layouts.app')` (or `layouts.admin`), `@section('title')`, optional `@section('header_sub')`, `@section('content')`.
- `config/smartmms.php` created now (company + support contact from `.env`) — 5B reuses it.

**Tests**: `AuthTest` (24), `PolicyTest` (9), `DeviceTokenMiddlewareTest` (6), plus Phase 1 (19). Total 59 tests.

**Stubs to replace later**: `Admin\DashboardController` + `admin/dashboard.blade.php` (Phase 5), `Family\BoardController` + `family/board.blade.php` (Phase 6), `welcome.blade.php` (Phase 5B).


---

## Phase 3 — Device API (firmware contract — field names fixed)  ✅ COMPLETE
`POST /api/device/sync` — middleware `device.token` + `throttle:60,1`.
- `DeviceSyncController` + `SyncRequest` validation (all optional except what firmware always sends)
- Step 1: update device row (`last_seen_at`, ip, rssi, fw, mac, temp, temp_alarm, time_valid)
- Step 2: events → `firstOrCreate` on `uid`; always return uid in `accepted_uids`; upsert `dose_log` only if schedule exists
  - confirmed → status confirmed + `confirmed_at`
  - snoozed → `snooze_count++`, status snoozed unless already confirmed/missed
  - missed → missed unless already confirmed
- Step 3: response `server_time`, `config`, `schedule_version`, `schedules` (only when version differs; enabled schedules of ACTIVE medicines; ordered by time; max 40; `name` ≤23, `dose` ≤19; `slot` or 0; `start`/`end` "" never null; no member → `[]`), `commands` (`["test"]` once, then clear), `accepted_uids`
- Service class `DeviceSyncService` to keep controller thin

**Done when:** the curl test from the README returns the expected JSON shape. ✔ verified with real HTTP (`artisan serve` + curl) and 35 feature tests (94 tests total).

### Phase 3 — what was actually built
- `routes/api.php`: `POST /api/device/sync` → `Api\DeviceSyncController` (invokable), middleware `throttle:60,1` then `device.token`. Throttle runs FIRST so wrong tokens are rate limited too (limit is per IP).
- `Http/Requests/Api/SyncRequest`: loose validation on purpose (all optional) so one odd field never locks a box out. Events are checked one by one in the service.
- `Services/DeviceSyncService` does the work: (1) update device row — only fields the box sent (missing `temp_c`/`temp_alarm`/`time_valid` keep old value; bad `ip` falls back to request IP), (2) events, (3) response.
- Events: `firstOrCreate` on `uid`; dose_log changed ONLY when the event is new (a resend never double-counts a snooze); each event in a DB transaction; `scheduled_for` floored to the minute so it matches `doses:generate` rows; `createOrFirst` on `(schedule_id, scheduled_for)`.
  - confirmed → confirmed (+`confirmed_at`, also overrides a server-swept `missed`); snoozed → `snooze_count++`, status snoozed unless confirmed/missed; missed → missed unless confirmed.
  - **Security:** a box may only change dose logs of schedules that belong to ITS member. Other member's schedule id → uid acknowledged, nothing changed.
  - uid always in `accepted_uids` (also for deleted schedule, unknown `type`, foreign-box uid collision). Event with no uid is skipped.
- Response: `server_time`, `config` (always), `schedule_version`, `schedules` ONLY when request version != device version (or request has none), `commands`, `accepted_uids`. Empty lists are `[]`, never `{}`.
- Schedules: enabled schedules of ACTIVE medicines of the box's member, ordered by time, max 40, `name` ≤ 23 bytes, `dose` ≤ 19 bytes (cut with `mb_strcut`, never splits a UTF-8 character → safe for firmware buffers), `slot` or 0, `start`/`end` `"YYYY-MM-DD"` or `""`, `units` int `0` for oral / float for insulin. No member → `[]`.
- `commands`: `["test"]` delivered once; cleared with a conditional UPDATE so two overlapping syncs cannot both get it.
- JSON uses `JSON_PRESERVE_ZERO_FRACTION` → `"temp_min":2.0`, `"units":8.0` exactly like the contract.
- `bootstrap/app.php`: `shouldRenderJsonWhen(api/*)` → API errors (422/429/…) are always JSON even if the box sends no `Accept` header.
- Test: `tests/Feature/DeviceApiTest.php` (35 tests) — covers every device test in the Phase 11 list below plus ownership, truncation, ordering, 40 cap, throttle, JSON-without-Accept.


---

## Phase 4 — Console commands & scheduler  ✅ COMPLETE
- `doses:generate` (hourly): pending `dose_logs` for today + tomorrow in device local TZ, for enabled schedules matching `days_mask` and start/end; `firstOrCreate`
- `doses:sweep` (every minute): pending/snoozed older than `scheduled_for + missed_after_minutes + 5 min` → `missed`
- `routes/console.php`: `Schedule::command('doses:generate')->hourly()`, `Schedule::command('doses:sweep')->everyMinute()`

**Done when:** running both commands on seeded data creates/updates rows correctly (idempotent). ✔ verified (18 tests, 112 total; also run with real `artisan` + `schedule:list` + `schedule:run`).

### Phase 4 — what was actually built
- `Services/DoseLogGenerator` (`generateAll()`, `generateForDevice()`, `generateForMember()`) + `Console/Commands/GenerateDoseLogs` (`doses:generate`).
  - Covers local today + tomorrow in each box's timezone, converts to UTC, one row per `(schedule_id, scheduled_for)` (idempotent; unique-violation race with the box's own sync is caught).
  - Only enabled schedules of ACTIVE medicines, matching `days_mask` + start/end (`Schedule::appliesOnLocalDate`).
  - Skips members without a box and families that are inactive (their boxes get 403 and could never confirm, so no fake "missed").
  - **Rule added:** a dose time earlier than the schedule's `updated_at` is NOT generated. Example: a schedule for 08:00 saved at 14:00 does not create a "missed" dose for 08:00 today (the box never knew about it). Edge: editing any field of a schedule only affects slots not yet generated, existing rows are never touched.
  - **Phase 7 must call `DoseLogGenerator::generateForMember($member)` after saving schedules** so the board shows the new dose at once instead of after the next hourly run.
- `Services/DoseSweeper` + `Console/Commands/SweepDoseLogs` (`doses:sweep`): pending/snoozed older than `scheduled_for + missed_after_minutes (of that member's box) + 5 min` → `missed` (bulk UPDATE per box). Members whose box was removed use 30 + 5 min. Confirmed/missed rows never change. A real `confirmed` event from the box later still turns `missed` into `confirmed` (tested end to end through the API).
- `routes/console.php`: `doses:generate` hourly, `doses:sweep` every minute, both `withoutOverlapping()` (needs the cache lock table — already in the default cache migration).
- Test: `tests/Feature/DoseCommandsTest.php` (18 tests: timezone/UTC maths, idempotency, weekdays, start/end, disabled/inactive, no box, inactive family, already-passed times, sweep boundaries, per-box missed_after, orphan members, late confirm, scheduler expressions).


---

## Phase 5 — Company admin area (`/admin`, login at `/login/system/admin`)  ✅ COMPLETE
Controllers: `Admin\DashboardController`, `Admin\FamilyController`, `Admin\DeviceController`, `Admin\ActivityController`, `Admin\RegistrationRequestController`.
1. **Dashboard:** totals (families, members, boxes, online), **pending account requests count (link)**, offline boxes list, recent activity
2. **Families:** list + search, create (family + owner login, temp password shown once, `must_change_password=true`), edit, activate/deactivate, reset owner password
3. **Boxes inventory:** create (serial auto-suggest `SMMS-0001…`, slot_count 1–6 default 4, optional family) → token shown ONCE (flash) + link to **printable setup sheet** (`@media print`: family, serial, token, website address, 5-step guide); assign/unassign; regenerate token; delete; live status; "Test box" button
4. **Activity log** page with pagination
5. **Account requests** (`/admin/requests`, UPDATED): list with filter pending/approved/rejected + search; detail page with all submitted info.
   - **Approve:** one click → form pre-filled from request (family name, owner name, email, phone, address) → creates family + owner login (temp password, shown once, `must_change_password=true`), marks request `approved`, links `family_id`. Duplicate email check against `users`.
   - **Reject:** reason textbox (internal note, optional "tell customer" copy text shown to admin to send by phone/WhatsApp).
   - No email sending in v1 (no mail server needed): admin contacts customer by phone/WhatsApp and shares the login; README notes optional mail hook.
   - Approve/reject logged in activity log.
- `ActivityLogger` service used everywhere (family/login/device/medicine/schedule events)

**Done when:** admin can create family + box, print sheet, token never retrievable afterwards. ✔ verified (36 feature tests, 148 total; plus a real-server curl walk-through with CSRF).

### Phase 5 — what was actually built
**Routes** (all inside the `/admin` group, names `admin.*`): dashboard; `requests` (index, show, approve form, approve, reject); `families` (index, create, store, show, edit, update, `PATCH active`, `POST reset-password`); `devices` (index, create, store, show, `setup-sheet`, `PATCH assign`, `POST regenerate-token`, `POST test`, `DELETE`); `activity`.
**Controllers** `Admin\{Dashboard,Family,Device,RegistrationRequest,Activity}Controller`; **Form Requests** `Admin\{StoreFamily,UpdateFamily,StoreDevice,AssignDevice,ApproveRegistration,RejectRegistration}Request` (friendly messages, emails lowercased).
**Services/support:** `FamilyProvisioner` (`create()` family + owner in one transaction, `resetOwnerPassword()`, `forgetSessions()`), `DoseSummary` (counts only), `Support\TempPassword` (10 chars, no look-alike characters like 0/O/1/l), `Support\Display` (UTC → company timezone for admin screens).
- **Dashboard:** families (active/total), members, boxes (in stock), online / offline of assigned boxes, pending-requests banner, offline boxes list (10), doses last 24 h (taken / missed / waiting / % on time), last 10 activities.
- **Families:** list + search (name, phone, owner name/email), create (temp password pre-filled, editable, auto-made if empty), show (details, logins, 7-day dose counts, boxes, "+ Add box"), edit (family + owner name/email), switch off/on (logins blocked, boxes get 403), reset owner password (ends their open sessions).
- **Login details card** (`partials/credentials-card`): shown ONCE after create / approve / reset, with a ready-to-send message and Copy button. Reload = gone.
- **Boxes:** list with filters (all / in stock / assigned / online / offline) + search; create (serial suggested `SMMS-0001…`, 1–6 compartments, optional family); show (live status, assign / move / unassign, Test box, make new token, delete); **setup sheet** (print-friendly: family, serial, compartments, website address, token, 5 steps, support contacts).
  - Token: only the SHA-256 hash is stored. Shown once on the box page; handed on to the setup sheet for exactly one more page (`sheet_token` flash). Reload of either page → token gone, sheet says "cannot be shown again, make a new token".
- **Account requests:** tabs Waiting / Approved / Rejected with counts + search; approve form pre-filled from the request (family, owner, email, phone, address, message as internal note); reject needs a reason and then shows a ready-to-send customer message; menu badge shows the waiting count.
- **Activity log:** filter by group + family name, paginated 30. Medical groups (`member`, `medicine`, `schedule`) show only "Medicine added" etc., **never names or details** (privacy rule). `ActivityLog::LABELS` gives plain-language text.
- **Reusable UI** for the next phases: `<x-field>` (input/textarea/select with label, hint, old(), error), `<x-btn>` (primary/secondary/success/warning/danger/ghost, link or button), `<x-stat>`, `<x-box-status>`, `<x-chip>`, `partials/flash`, `partials/credentials-card`, print CSS (`.no-print`), copy button (`<button data-copy="#id">`).
- Decision: kept `ActivityLog::record()` (used by observers + controllers) instead of a separate `ActivityLogger` class — same thing, one less layer.
- Config added: `WEBSITE_ADDRESS` (what the BOX types in; falls back to `APP_URL`; use the PC LAN IP for a local demo) and `DISPLAY_TIMEZONE` (default `Asia/Dhaka`).
- Test: `tests/Feature/AdminAreaTest.php` (36 tests): access control, dashboard, every family action, token/password shown once, token hash only, sheet content, assign/move, regenerate kills old token, test command reaches the box via the API, delete, inventory filters, requests approve/reject/double-approve/existing email, activity privacy + pagination, timezone.


---

## Phase 5B — Public website + account request (NEW)  ✅ COMPLETE
Public, no login. Layout `layouts/public.blade.php` (Tailwind CDN, mobile-first, header nav: Home / How it works / Why SmartMMS / Support / FAQ / **Request account** button / **Login** link → `/login`). Footer: support phone, WhatsApp, email, hours. No admin link anywhere.
Controllers: `Public\PageController` (static pages), `Public\RegistrationRequestController` (form + store). Support contact details in `config/smartmms.php` (read from `.env`: `SUPPORT_PHONE`, `SUPPORT_WHATSAPP`, `SUPPORT_EMAIL`, `SUPPORT_HOURS`, `COMPANY_NAME`) so no hardcoding in views.

**Pages**
1. **Home `/`:** hero ("Never miss a dose. One dashboard for the whole family."), 3-step summary, key features (per-member box, slot LED + beep, missed-dose alert, diabetes tools), CTA "Request account" + "Login".
2. **How it works `/how-it-works`:** step-by-step story: (1) request account / company sets up family → (2) receive box(es) + setup sheet → (3) connect box to Wi-Fi (5 steps) → (4) family adds medicines from one dashboard → (5) box beeps + slot LED lights, press Confirm → (6) family sees taken/missed on dashboard. Includes the button + LED guide summary and a "what the website never does" note (no dose calculation).
3. **Why SmartMMS `/why-smartmms`:** why a family needs it — forgotten/double doses, elderly parents, children, multiple medicines, diabetic insulin timing + glucose log, one place for all members, caregiver visibility when away, insulin storage temperature alarm. Honest disclaimer (reminder tool, not a medical device).
4. **Human support `/support`:** how real people help — company sets up account and boxes for you, phone/WhatsApp/email with hours, onboarding call, box replacement/reset help, password reset by company, what to prepare before calling (serial number, family name), expected response time. Privacy note: company staff cannot see medicine details (only device status/dose counts).
5. **FAQ `/faq`:** collapsible Q&A (vanilla JS/`<details>`): cost/ownership, Wi-Fi lost, power cut, offline box, wrong time, lost token, add relatives' logins, data privacy, cancel account.
6. **Request account `/request-account`:** form (family name, contact name, email, phone, address, number of members, message). `StoreRegistrationRequest` validation with friendly messages; honeypot field + throttle (`throttle:5,10`) against spam; CSRF. On success → `/request-account/thanks` page: "We received your request. Our team will contact you within 1 working day. You can log in after the company approves."
   - Duplicate guard: same email already `pending` → friendly message "Request already received".
   - Existing user email → "This email already has an account. Please login."

**Routing changes caused by public site**
- `/` is the public landing page. Family home (Board) moves to `/dashboard`. Logged-in family visiting `/` still sees public page (small "Go to dashboard" button in header).

**Done when:** anonymous visitor can read all pages on a phone, submit a request, see it as `pending` in `/admin/requests`; admin approve creates family + owner who can log in at `/login`. ✔ verified (21 feature tests, 169 total; real server: pages, CSRF form, screenshots on desktop 1280 px and phone 390 px).

### Phase 5B — what was actually built
- **Routes:** `/` (home), `/how-it-works`, `/why-smartmms`, `/support`, `/faq`, `GET|POST /request-account` (`throttle:5,10`), `/request-account/thanks`. Route names `home`, `site.how|why|support|faq`, `site.request`, `site.request.store`, `site.request.thanks`. Old `welcome` view deleted.
- **Controllers** in `Http/Controllers/Site/` (named `Site`, not `Public`: `public` is a PHP keyword) `PageController`, `AccountRequestController`; `Requests/Site/RequestAccountRequest`.
- **Layout** `layouts/public` (sticky header with mobile menu, footer with phone / WhatsApp / email / hours from `config/smartmms.php`, medical disclaimer). Logged-in people see "Go to my dashboard" instead of Log in. **No link to the admin login anywhere** (tested on every public page).
- **Pages:** Home (hero + a picture of the family board, 3 steps, 6 features, support strip, call to action), How it works (6 steps, the two buttons, the LED guide, "what SmartMMS does not do"), Why SmartMMS (8 reasons + disclaimer), Human support (phone / WhatsApp / email cards with `tel:`, `wa.me`, `mailto:` links, how we help, what to have ready, response time, privacy note), FAQ (13 questions, `<details>`), Request form, Thanks.
- **Form:** family name, your name, email, phone (required, digits + - ( ) only), address, number of people (1–20), message. Friendly errors, keeps what was typed, honeypot field, CSRF. Creates a `pending` request with the visitor's IP; **no user or family is created**.
  - Same email already pending → "We already have a request from this email…". Email that already has a login → "This email already has an account. Please log in." (a previously rejected email may ask again).
  - Bots that fill the hidden field get the normal thank-you page, nothing is saved, and they learn nothing about existing accounts.
  - Thanks page works only right after sending (flash), otherwise it goes back to the form.
  - Customer text is escaped everywhere; tested with `<script>` in the message on the admin pages.
- `layouts/base` got an optional `@section('description')` meta tag.
- Test: `tests/Feature/PublicSiteTest.php` (21 tests) incl. the whole journey: request → admin sees banner → approve → family logs in with the temporary password → forced to change it.

**Content to confirm with the company / firmware team before launch** (written from the spec, not from the real product):
- FAQ promises: answer calls in opening hours, requests and emails within **1 working day** (also on the thanks page); account can be switched off on request; price is told before anything starts.
- FAQ says a box that loses Wi-Fi/power cannot remind or sync and unconfirmed doses show as missed, and "the box sends what it recorded" when Wi-Fi returns. The spec says unsent events are resent by uid, but whether the box also keeps reminding offline depends on the firmware: if it does, say so in the FAQ.
- Support page: setup call, reset/replace boxes, "we print a setup sheet" are stated as services.
- Phone numbers / hours are placeholders from `.env` (`SUPPORT_*`, `COMPANY_NAME`).


---

## Phase 6 — Family area core: Board + Members (home = `/dashboard`)  ✅ COMPLETE
- `Family\BoardController`: card per member (name, relation, type badge, colour dot, box online/offline chips, today's doses sorted by time with slot chip / dose / status chip, "3/5 taken" progress); alert strip (offline box, temp alarm, missed dose, out-of-range glucose); big "+ Add medicine" button
- `Family\MemberController` CRUD: "Diabetic member" switch reveals `diabetes_type` + glucose low/high; assign one of family's unassigned boxes (shows serial + slot_count); delete = owner only
- Helper `TodayDoses` service (local-time day window → UTC range)

**Done when:** board shows seeded data with correct local-time doses and alerts. ✔ verified (53 feature tests added: board 23, members 21, open-dose cleanup 9 → 224 total; plus real screenshots of the board, members, member form and admin pages on desktop and phone).

### Phase 6 — what was actually built
- **Family board** (`/dashboard`, `Family\BoardController`): one card per member (colour dot, name, relation, age, Diabetic badge), box chips (online / offline with "last seen", "No box yet", temperature alarm, "Clock not set"), today's doses sorted by local time with a **coloured slot chip** (`<x-slot-chip :number="…">`), medicine + strength, dose text, Insulin chip, before/after meal chip, status chip, progress bar "3/5 taken". Big "➕ Add medicine" button appears when the Phase 7 route exists. Empty family → "Add the first member". Reloads itself every 60 s while visible.
- **Status labels** (`Support\DoseStatus`, reused later by History / Diabetes): ✔ Taken (green), ✖ Missed (red), ⏰ Snoozed (amber), 🔔 Due now (amber, pending and time has passed), Waiting (grey).
- **Today** = the calendar day in the member's box timezone (default `DEFAULT_TZ_OFFSET_MIN=360` if no box), converted to a UTC range (`Services\TodayDoses`). Open doses of a switched-off schedule / inactive medicine are hidden; taken ones stay.
- **Alert strip** (`Services\BoardAlerts`): red first = temperature alarm, missed doses today, last glucose Low/High within 24 h (diabetic only); then amber = box offline / never connected. No alerts → green "No problems right now".
- **Members** (`/members`, `Family\MemberController`, `Family\SaveMemberRequest`): list with type, box serial + slots, online state; add / edit form (name, relation suggestions, age, 8-colour picker, notes, "Diabetic member" switch revealing type + low/high targets, give a free box); remove (owner only, confirm dialog, deletes medicines/schedules/history, the box stays with the family and becomes free). Diabetic targets are kept when switching back to General. Menu item "Members" appears by itself.
- **Boxes in the member form:** only free boxes of the family (+ the member's own) are listed. Any family login may give a free box to a member who has none; **taking a box away or swapping it is owner-only** (`DevicePolicy::unassign`), and the whole save is rolled back if refused. Boxes of other families / company stock / already used boxes are rejected with a friendly message. Giving a box bumps its `schedule_version` and is logged.
- `Controller` now uses `AuthorizesRequests` (`$this->authorize()` in every family controller). `member.created` is logged (admin sees only "Member added").
- **Seeder:** `DatabaseSeeder` is a no-op until Phase 10 (the Laravel default made a login that belonged to no family).


---

## Phase 7 — Add-medicine wizard + medicines & schedules  ✅ COMPLETE
> **Already done for Phase 7 (earlier phases):** `DoseLogGenerator::generateForMember()` (call it after saving schedules), open doses are cleaned up when a schedule/medicine changes or is switched off (`ScheduleObserver` / `MedicineObserver`), `x-slot-chip`, `DoseStatus`, `<x-field>`, `<x-btn>`, policies (`MedicinePolicy`, `SchedulePolicy`). Nav items `medicines.create` and `medicines.index` appear when those routes exist. Deleting a schedule/medicine cascades its dose history, so the UI should offer "Switch off" first and warn before "Delete".
- `Family\MedicineWizardController` (single page, vanilla-JS steps): member → name/strength/kind (insulin reveals `insulin_type`) → visual slot grid (occupied greyed with medicine name; uses member's device `slot_count`) → multi time chips (one schedule row per time) → day picker (7 checkboxes → `days_mask`, "Every day" default) → dose text / insulin units / meal relation / start-end → summary ("Rahim's box will beep at 08:00 and 20:00 and light compartment 2.")
- `StoreMedicineWizardRequest`: slot in 1..slot_count, unique among member's ACTIVE medicines (message "Compartment 2 already holds Metformin"), insulin_type + units required for insulin
- `Family\MedicineController` + `Family\ScheduleController`: list/edit/disable/delete per member; weekly timetable view; "Test box" button (`pending_command='test'`)
- All writes wrapped in DB transaction; activity logged; observers bump version

**Done when:** wizard creates medicine + N schedules in one submit; duplicate slot rejected with friendly message. ✔ verified (48 feature tests added → 272 total) **and the wizard JavaScript driven in a real headless browser: 31/31 checks passed**, including the final submit, redirect and success message; screenshots of the wizard, medicines page and edit page on phone and desktop.

### Phase 7 — what was actually built
- **Routes:** `medicines.index|create|store|edit|update|toggle|destroy`, `schedules.create|store|edit|update|toggle|destroy` (URLs `/medicines/{medicine}/times/create`, `/times/{schedule}/edit` …), `boxes.test` (`POST /boxes/{device}/test`, reused by the Boxes page in Phase 8).
- **Add-medicine wizard** (`/medicines/create?member=ID`, `Family\MedicineController`, `SaveMedicineRequest`): 6 steps with a progress dots row — 1 Who (cards with colour dot + box info), 2 Medicine (name, strength, Tablet-or-other / Insulin cards, insulin type, notes), 3 Compartment (picture of the box: free / grey with the medicine's name / "No compartment"), 4 Times (quick buttons Morning 08:00 / Noon 13:00 / Evening 20:00 / Night 22:00, any time, chips; one schedule row per time), 5 Days (Every day + 7 day buttons) and dose (text, or insulin units + the "no dose advice" notice; meal relation; start/end date), 6 Check (the sentence "Rahim's box will beep at 08:00 and 20:00 and light compartment 2." + details + Save). Each step is checked before Next with a plain message; Back keeps what was typed. After a server error every step is shown at once (`data-wizard-off`) so nothing is hidden.
- **Same sentence on the server** (`Support\ScheduleSummary`) is the success message after saving; days other than "every day" appear as `(Mon, Wed)`; a member without a box gets "has no box yet. Once a box is given it will beep at …".
- **Rules:** compartment must exist on the member's box (1…`slot_count`), must be free among the member's ACTIVE medicines ("Compartment 2 already holds Metformin."), a member without a box can only choose "No compartment"; insulin needs type + units (0.5–300; dose text is made as "8 units"); tablets need a dose text; 1–12 distinct times; at least one day; end date not before start. `Services\SlotAllocator` holds the slot rules; `Services\MedicineService` does every write in a transaction and re-checks the slot under a row lock (two people saving at once cannot take the same compartment — tested).
- **Medicines & times page** (`/medicines`, one member at a time via coloured pills): the box card with status and **Test box** button (box beeps and chases the lights within its sync interval, shows "Test is waiting for the box"), "Add medicine for X", every medicine with its slot chip / insulin chip / Switched off chip and its times, and **the week at a glance** table (rows = times, columns Sun…Sat, only enabled times of active medicines; `Services\WeeklyTimetable`).
- **Edit medicine** (`/medicines/{id}/edit`): name, strength, insulin type, notes, compartment picture (its own compartment stays selectable; the kind cannot be changed), its dose times with Edit / Switch off / Delete, "+ Add times", and a "Stop this medicine" box (Switch off keeps history; Delete removes everything, confirm dialog).
- **Switch off / on:** off frees the compartment, deletes open doses, the box stops reminding (version bump); on needs the compartment to be free (else an error naming the holder) and generates the doses at once. Same for a single dose time.
- **After every save** `DoseLogGenerator::generateForMember()` runs, so today's doses are on the board immediately (tested end to end: save → board shows "0/2 taken").
- **End-to-end checks in tests:** after the wizard, a box sync returns the new schedules with `slot`, `time`, `days`, `meal`, `kind`, `units` (7.5 kept).
- **Authorization:** every action is checked with the policies; another family's medicine/time/box gives a 403 page; the company gets 403 on all of it; relatives may do everything here.
- Tests: `MedicineWizardTest` (26), `MedicineManagementTest` (22).


---

## Phase 8 — Boxes page, History, Family logins, Profile  ✅ COMPLETE
- `Family\BoxController`: per-box settings form (tz offset, snooze, missed-after, sync interval, buzzer, temp monitor + min/max), live status (last seen, RSSI, fw, temp, clock valid), "Connect your box" 5-step guide, button guide (Confirm / Snooze / 5 s hold / 15 s hold), LED guide; owner-only unassign
- `Family\HistoryController`: filters (member, date range, status), coloured chips, paginate, CSV export (streamed)
- `Family\FamilyLoginController` (owner only): create/disable relative logins (role `family_user`, temp password, must change)
- `ProfileController`: name + change password

**Done when:** settings change bumps device `schedule_version`; CSV downloads with filters applied. ✔ verified (61 feature tests added → 333 total; CSV downloaded from a real server; screenshots of Boxes, History, Logins on phone and desktop).

### Phase 8 — what was actually built
- **Boxes** (`/boxes`, `Family\BoxController`): one card per box of the family (stock and other families' boxes are invisible): serial, member (colour dot) or "Not given to anyone yet", compartments, Online/Offline/Never connected chip, last seen, Wi-Fi signal in words (Strong / Good / Weak / Very weak + dBm), firmware, clock correct / not set, **storage temperature** with chip (In range / Out of range / Alarm / Not watched / No reading yet) and the safe range, the current settings, buttons ⚙ Settings, 🔔 Test box, "Take away from X" (owner only). A box with no member shows "Give this box to [member without a box]". The token is never shown anywhere.
- **Guides on the same page** (collapsible): *Connect your box to Wi-Fi* (5 steps with `SmartMMS-Setup-XXXX`, 192.168.4.1, the website address with a Copy button from `WEBSITE_ADDRESS`; open by default while a box has never connected), *The two buttons* (Confirm, Snooze, hold both 5 s = setup mode, 15 s = factory reset), *What the lights mean* (slot light, yellow steady / fast blink, green, red, red double blink).
- **Box settings** (`/boxes/{id}/edit`, `UpdateBoxSettingsRequest`): timezone (`Support\TimezoneOptions`: UTC−12:00 … +14:00 with places such as "Bangladesh (Dhaka)", India +05:30, Nepal +05:45; an offset set by the company that is not in the list is kept), snooze 1–30 min, missed-after 5–240 min (must be longer than snooze), buzzer on/off, temperature watch on/off + lowest/highest safe °C (highest > lowest), check-in interval 15–600 s. Saving changes the box's `schedule_version` (only if a value really changed), so the box reads the new `config` at its next sync — tested through the API. Helper text about insulin storage.
- **Give / take away a box:** any family login can give a free box to a member who has none; only the owner can take it away (`DevicePolicy::unassign`); the box stays with the family.
- **History** (`/history`, `Family\HistoryController`, `Services\HistoryReport`, `HistoryFilterRequest`): filters Who / From / To / Status, default = last 7 days; summary tiles (Taken, Missed, Waiting or snoozed, % taken on time + number of doses); table with local date and time of EACH member's box, slot chip, dose, status chip, "at HH:MM" taken time, snooze count; 25 per page; only doses that already happened; each member's date range is converted with their own box timezone; range is cut to 366 days; other families' members cannot be filtered (friendly error).
- **CSV** (`/history/export`, same filters, streamed in chunks of 500): UTF-8 with byte-order mark (Excel shows Bangla), columns Date, Time, Member, Medicine, Strength, Compartment, Dose, Status, Taken at, Snoozes; file name `smartmms-history-FROM_to_TO.csv`; **spreadsheet formula injection guard** (`Support\Csv::safe`: cells starting with `= + - @` get a leading apostrophe).
- **Family logins** (`/logins`, owner only, `Family\RelativeLoginController`, `FamilyLoginPolicy`): list (owner row read-only), "+ Add a login" (name, email, temporary password pre-filled/auto), the one-time login card with a ready message ("Here is your login for the X SmartMMS account…"), **Switch off** (logged out at once: sessions deleted + blocked at the next click), Switch on, **New temporary password** (kills sessions, must change again). Role and family come from the server, never the form; the owner cannot touch their own login, another owner or another family's logins (403). Logged: `login.created|disabled|enabled|password_reset`.
- **Profile** (`/profile`, both areas, `ProfileController`): change your name (email, role and family cannot be changed here), link to Change password; menu item "Profile" replaces "Change password" in both sidebars.
- Tests: `BoxesPageTest` (19), `HistoryTest` (19), `FamilyLoginsTest` (16), `ProfileTest` (6).


---

## Phase 9 — Diabetes section (`/diabetes`)  ✅ COMPLETE
Sidebar group visible only when family has a diabetic member.
- `Family\DiabetesController`: member picker (auto-open if only one); overview with "Insulin" and "Tablets/Other" columns (units, insulin type, meal relation, slot, status)
- Glucose: latest reading coloured Low / In range / High vs member targets; 7-day average; time-in-range %; quick-add (value mg/dL, context, time default now, note); table with edit/delete; Chart.js line chart 7/14/30 days with shaded target band; CSV export
- Insulin-only schedule page
- Insulin storage panel (current temp, limits, status + helper text from spec)
- Disclaimer banner on every diabetes page: "SmartMMS is a reminder and logging tool. It does not calculate or recommend insulin doses and is not a medical device. Follow your doctor's prescription."
- `GlucoseRequest` validation (value range sanity, context enum)

**Done when:** chart renders with target band; time-in-range matches manual calculation on seed data. ✔ verified (39 feature tests → 372 total; the chart driven in a real headless browser: Chart.js loads from the CDN, 3 datasets, target band filled, dots coloured, 14-day axis; screenshots on phone and desktop). Time in range checked against a hand calculation in a test (5 readings 60/100/120/200/250 → average 146, in range 40 %).

### Phase 9 — what was actually built
- **Menu:** the "Diabetes" group + "Diabetes care" appear only when the family has a diabetic member. `/diabetes` opens the member straight away if there is only one; with several it shows a picker (latest glucose + chip per member).
- **Access:** only members marked Diabetic of your own family. Another family's member → 403; a general member of your family → 404; company/guests as before.
- **Disclaimer** on EVERY diabetes page (exact spec text), tabs *Overview | Glucose log | Insulin schedule* and member pills.
- **Overview** (`/diabetes/{member}`): latest glucose, coloured **⬇ Low (red) / ✔ In range (green) / ⬆ High (amber)** against the member's targets; 7-day average, % in range, readings, low/high counts ("in range" = share of readings between the targets, explained on screen); quick-add form; **today's doses in two columns "Insulin" and "Tablets and other"** (time, medicine, units, insulin type chip, meal chip, slot chip, status chip); insulin storage panel.
- **Glucose log** (`/diabetes/{member}/glucose`): add / edit / delete readings (value mg/dL 20–600 whole numbers, when measured = fasting / before meal / after meal / bedtime / any other time, date-time defaulting to now in the member's box timezone, note), numbers for the chosen window (7 / 14 / 30 days: average, % in range, count, lowest/highest, low/high), **Chart.js line chart** with the target band shaded (Chart.js 4.4.1 from cdnjs), dots coloured by result, tooltips with date, value and context, a 20-per-page table with who entered it, **CSV** export of the window (BOM, local times, formula-safe).
- **Insulin schedule** (`/diabetes/{member}/insulin`): insulin medicines only, with units, type, slot, days, meal, switched-off marks, "Add insulin" and Edit links.
- **Insulin storage panel** (overview + insulin page): current temperature, state chip (In range / Out of range / Alarm / Not watched), safe range, last reading, and the spec's helper text word for word, with a link to the box settings. `Device::temperatureState()` is shared with the Boxes page.
- Times are typed in the member's box timezone and stored in UTC; the chart receives times shifted to local time so labels are correct.
- Services/support: `GlucoseStats` (latest, summary with SQL aggregates, chart data), `Support\GlucoseLevel`, `GlucoseRequest` (policy check BEFORE validation, so another family's member is a 403).
- Tests: `DiabetesTest` (39).


---

## Phase 10 — Seeders  ✅ COMPLETE
`DemoSeeder`:
- super admin `admin@smartmms.test` / `password`
- family "Rahman Family", owner `owner@smartmms.test` / `password`, plus one `family_user`
- members: Mother (general), Father (diabetic, type2), Child (general)
- boxes SMMS-0001..0003 (slot_count 4) assigned; father's token = `DEMO_DEVICE_TOKEN_CHANGE_ME_0123456789ab` (hash only stored); print all demo tokens to console
- father: Metformin slot 1, rapid insulin 8 u before meal slot 2, long-acting 20 u at 22:00 slot 3; mother + child 1–2 oral medicines each
- 2 weeks random glucose readings for father
- 2 demo `registration_requests`: one `pending` ("Hossain Family"), one `rejected` (shows reject flow)
- `DatabaseSeeder` calls `DemoSeeder`

✔ verified (14 tests → 386 total) and with a real server: `migrate --seed`, the README curl test with the demo token (returns the father's 6 schedules), owner and company logins and every page of both areas return 200.

### Phase 10 — what was actually built
- `database/seeders/DemoSeeder.php`, called by `DatabaseSeeder`. Printed at the end: a table of logins and a table of box tokens.
- **Logins** (password `password`, no forced change so the demo opens straight away): company `admin@smartmms.test` (`/login/system/admin`), family owner `owner@smartmms.test` (Rahim Rahman), relative `relative@smartmms.test` (Salma Rahman, `family_user`).
- **Family** "Rahman Family" with **Rahima** (mother, general, 62), **Karim** (father, diabetic type 2, targets 70–180, 66) and **Tanvir** (child, general, 9); boxes **SMMS-0001** (mother), **SMMS-0002** (father) and **SMMS-0003** (child), 4 compartments each, Dhaka time. The father's box has token `DEMO_DEVICE_TOKEN_CHANGE_ME_0123456789ab` (only the hash is stored) and has "already connected" (firmware 2.1.0, 5.2 °C, clock correct) so the Diabetes page shows a temperature. The other tokens are random and printed once. Extra: **SMMS-0004** in the company's stock to try "assign to a family".
- **Medicines:** father — Metformin 500 mg slot 1 (08:00 and 20:00, after meal), Insulin rapid slot 2 (8 units before meal at 07:45, 13:00, 19:45), Insulin long slot 3 (20 units at 22:00); mother — Losartan 50 mg slot 1 (08:00), Vitamin D slot 2 (21:00); child — Vitamin C slot 1 (09:00).
- **History:** doses for the last 7 days and the doses of today that already passed (≈86 % taken, ≈8 % missed, some snoozes) and one missed dose for the child today so the board shows an alert; later doses today/tomorrow are pending. Schedules are saved "two weeks ago" so every dose time of today counts as due.
- **Glucose:** 14 days × 4 readings for the father (fasting, before meal, after meal, bedtime) with a few lows/highs for the chart; the newest is 128 (in range) so the board starts calm.
- **Account requests:** one pending ("Hossain Family"), one rejected ("Demo Rejected Family") with a reason.
- The history is the same every time (seeded random numbers). Running it twice does nothing ("Demo data is already there"). **It refuses to run in production** (public passwords and token). Date-dependent rows are built relative to "now".
- Tests: `DemoSeederTest` (14): counts, logins and hashes, boxes and members, token hash and a real sync with it, medicines and the slot rule, glucose, dose states, sweeper leaves it alone, board shows the demo day and the alert, repeatable data, requests, every page of both areas, idempotent, production refusal.

---

## Phase 11 — Tests (Pest or PHPUnit feature tests)  ✅ COMPLETE
`DeviceApiTest` (✅ already written in Phase 3, 35 tests):
- invalid token → 401
- inactive family → 403
- schedules (with `slot`) returned when version differs; omitted when equal
- `config.slot_count` present
- duplicate event uid accepted twice, stored once
- confirmed event updates dose_log
- `commands:["test"]` returned once then cleared

`FamilyIsolationTest`:
- family user cannot read another family's member (403/404)

`MedicineSlotTest`:
- duplicate slot for same member rejected

`AuthUrlTest` (NEW):
- family owner can log in at `/login`, cannot log in at `/login/system/admin`
- super_admin can log in at `/login/system/admin`, cannot log in at `/login`
- guest hitting `/admin` redirected to `/login/system/admin`; guest hitting `/dashboard` redirected to `/login`
- family user hitting `/admin` → 403

`RegistrationRequestTest` (NEW):
- public form creates `pending` request, no user/family created
- duplicate pending email rejected with friendly message
- admin approve creates family + owner (`must_change_password=true`) and marks request approved
- admin reject stores reason
- family user cannot open `/admin/requests`

Already done in Phase 1: `ModelsAndObserversTest` (observer bumps, token hash, online status, days mask).

Extra (cheap, valuable): observer bumps `schedule_version`; sweep marks stale doses missed; forced password change redirect; public pages return 200.

**Done when:** `php artisan test` all green. ✔ **395 tests, 2260 assertions, all green on SQLite (in memory) AND on a real MySQL 8.0.46 server (strict mode with `ONLY_FULL_GROUP_BY`).**

### Phase 11 — what was done
- PHPUnit (ships with Laravel 11) instead of Pest: zero extra install. `phpunit.xml` runs on SQLite in memory by default, so `php artisan test` needs no database.
- Every test the specification lists exists, in detail in the feature files and **one by one in the spec's own words in `tests/Feature/SpecChecklistTest.php`**: invalid token 401; inactive family 403; schedules (with `slot`) when the version differs and omitted when equal; `config.slot_count`; duplicate uid accepted twice and stored once; confirmed event updates the dose log; `commands:["test"]` once then cleared; a family user cannot read another family's member (403); duplicate slot for the same member rejected.
- Test files and counts: `ModelsAndObserversTest` 19, `AuthTest` 23, `PolicyTest` 9, `DeviceTokenMiddlewareTest` 6, `DeviceApiTest` 35, `DoseCommandsTest` 18, `AdminAreaTest` 36, `PublicSiteTest` 21, `FamilyBoardTest` 23, `MemberCrudTest` 22, `OpenDoseCleanupTest` 9, `MedicineWizardTest` 26, `MedicineManagementTest` 22, `BoxesPageTest` 19, `HistoryTest` 19, `FamilyLoginsTest` 16, `ProfileTest` 6, `DiabetesTest` 39, `DemoSeederTest` 14, `SpecChecklistTest` 9 (+ the admin-command tests from Phase 12).
- **Real MySQL check:** a throwaway MySQL 8 server was started from the scratch folder (own data dir, port 3399, so the machine's MySQL is not touched) and the suite was run with `DB_CONNECTION=mysql DB_HOST=127.0.0.1 DB_PORT=3399 DB_DATABASE=smartmms_test DB_USERNAME=… DB_PASSWORD=… php artisan test`. Only one test needed a fix (it hard-coded row id 1; MySQL does not reset auto-increment inside the test transaction). `migrate:fresh --seed` was run on MySQL too.
- **PSR-12:** `pint.json` uses the strict `psr12` preset; `vendor/bin/pint --test` passes. No TODO/FIXME in the code.
- Things the tests cover that are easy to miss: privacy (the company never sees medicine names), CSV formula injection, one-time token / password display, double-submit protection, timezone day windows, open-dose cleanup, forced password change, throttle, 403 vs 404 rules.
- Browser checks that feature tests cannot do were run separately in headless Chromium: the wizard (31 checks) and the glucose chart (see Phase 7 and 9).


---

## Phase 12 — README + final verification  ✅ COMPLETE
README contents:
1. `composer create-project laravel/laravel smartmms`, copy files in
2. `.env` MySQL settings
3. `php artisan migrate --seed`
4. `php artisan serve --host=0.0.0.0` (use PC LAN IP e.g. `http://192.168.0.10:8000` as "Website address" in box setup portal)
5. `php artisan schedule:work` + production cron line `* * * * * cd /path && php artisan schedule:run >> /dev/null 2>&1`
6. curl test:
   ```
   curl -X POST http://localhost:8000/api/device/sync -H "X-Device-Token: DEMO_DEVICE_TOKEN_CHANGE_ME_0123456789ab" -H "Content-Type: application/json" -d '{"fw":"2.1.0","schedule_version":0,"events":[]}'
   ```
7. Demo logins table (admin: `/login/system/admin`; family: `/login`) + public site at `/` + `.env` support contact keys
8. One-line notes for ambiguous choices (see below)

Final checks: run migrations fresh + seed, run tests, run curl, click through admin → family → wizard → diabetes flows, PSR-12 pass (`pint`), no TODOs / pseudo-code.

---

## Decisions made (ambiguity → simplest option)
- Session driver `database`/`file`; no queue worker needed (scheduler only).
- `days_mask`: bit0 = Sunday … bit6 = Saturday.
- Device local date computed from `tz_offset_min` (no DST handling).
- Temp password shown once via flash session, never stored in plain text.
- Plain device token shown once; only sha256 stored. Regenerate = new token, old invalid.
- Deleting a medicine deletes its schedules; past `dose_logs` kept (schedule_id FK nullOnDelete/cascade decided in migration — logs keep history via `device_events`).
- Super admin cannot open family routes (role middleware), sees counts only.
- Public "registration" is only a request form (no password, no login). Account exists only after admin approves or creates it. Replaces the old "no public registration page" rule — still no self-signup.
- Admin login URL is `/login/system/admin` (obscurity only; real protection = role check + throttle). Admin and family logins give identical neutral errors.
- No email/SMS in v1: admin shares temp password by phone/WhatsApp. Mail notification = optional later phase.
- Public page copy (how it works / why / support / FAQ) is static Blade, support contacts from `config/smartmms.php`.
- Pest vs PHPUnit: PHPUnit (ships with Laravel 11, zero extra install).
- Phase 1–4 are backend-only and can be verified via tests/curl before any UI exists.

## Suggested build order & checkpoints
| Checkpoint | After phase | Verify with |
|---|---|---|
| A — API alive | 0–4 | curl + `doses:*` commands |
| B — Company side | 5 | browser `/login/system/admin` → `/admin`, requests approve/reject |
| B2 — Public site | 5B | browser `/`, submit request → approve → login at `/login` |
| C — Family side | 6–8 | browser, wizard flow |
| D — Diabetes | 9 | browser, chart |
| E — Ship | 10–12 | `migrate:fresh --seed`, `php artisan test` |

### Phase 12 — result
- `README.md` written with the exact steps: requirements, **install and run** (`composer install`, `.env`, `key:generate`, create MySQL database, `migrate --seed`, `php artisan serve --host=0.0.0.0`, `schedule:work`), **alternative path** (`composer create-project laravel/laravel` + the list of files to copy), demo logins, the LAN website address for the boxes (`WEBSITE_ADDRESS`), scheduler + production cron line, three curl tests (the spec's exact one), tests (SQLite and MySQL), a go-live checklist, a map of the code, one-line decisions, troubleshooting.
- **Both README paths were executed from scratch and work:** (A) a clean copy of the project: `composer install` → `.env` → `key:generate` → `migrate --seed` on MySQL → serve → the curl test (6 schedules, `slot_count` 4) → scheduler → `php artisan test` (406 green) → `smartmms:create-admin`; (B) a brand new `composer create-project laravel/laravel:^11.0` with the files copied → same steps (408 green = ours + Laravel's 2 default example tests).
- Final numbers: **406 tests / 2364 assertions green on SQLite and on MySQL 8.0 (strict mode); `pint --test` (PSR-12) passes; 22 test files, 96 PHP classes, 76 Blade views.**
- New in this phase (found while writing the README): `php artisan smartmms:create-admin {email} [--name] [--password] [--reset]` — on a live server the demo seeder is refused, so there would be no company login otherwise. It asks for a hidden password, refuses weak ones, never touches family logins, `--reset` sets a new password (and switches the login on). 6 tests.
- **Security finding:** Laravel 11.57.2 (last 11.x) has 5 advisories that are fixed only in Laravel 12/13 (`composer audit`): CRLF in the default `email` rule (high), XSS in the debug page, signed-URL path confusion, concurrency task output. SmartMMS sends no mail, uses no signed URLs or concurrency, and has `APP_DEBUG=false` in the go-live list, but as a precaution **every email field now rejects control characters** (`not_regex`), trailing line breaks/NUL are trimmed, 5 tests. The specification demands Laravel 11, so the framework was NOT upgraded; README section 8 tells the owner to plan an upgrade.

---

## FINAL SUMMARY (what the product owner should check before launch)
**Done:** all 13 phases (0–12 incl. 5B). Everything in the specification is implemented: company area, public site + account requests, device API, scheduler, family board, members, medicine wizard, schedules, boxes, history + CSV, family logins, profile, diabetes section, seeders, tests, README.

**Please check / decide (not code problems):**
1. **MySQL login:** `.env` in this folder still has `DB_USERNAME=root` with an empty password. Create the database `smartmms` and put your MySQL user and password in `.env`, then `php artisan migrate --seed`. (The machine's MySQL asked for a root password, so the suite was run on a separate throwaway MySQL 8 instead.)
2. **`WEBSITE_ADDRESS`** in `.env` = the PC's LAN address, for example `http://192.168.0.10:8000` (printed on the setup sheet; a box cannot reach `localhost`).
3. **Company contact details** (`COMPANY_NAME`, `SUPPORT_PHONE`, `SUPPORT_WHATSAPP`, `SUPPORT_EMAIL`, `SUPPORT_HOURS`) are placeholders.
4. **Public-site wording written from the spec, not from the real product** (see "Content to confirm" in Phase 5B): 1-working-day reply, what happens to a box when Wi-Fi or power is lost (depends on the firmware), setup call / reset / replace services.
5. **Laravel 11 is out of security support** (see above): plan an upgrade after launch.
6. **Firmware:** the API follows the contract exactly (field names, `schedules` only when the version differs, `config` always, `commands`, `accepted_uids`). Check a real box once against `POST /api/device/sync`; the token is sent in the `X-Device-Token` header, so use HTTPS in production.
7. Pages were checked visually in headless Chromium on phone and desktop widths and the two JavaScript parts (the wizard, the chart) were driven in a real browser, but not on a physical phone or in other browsers.
8. Not built (not in the specification): email/SMS sending, languages other than English, push notifications, payments, a way for a family to delete its own account (the company switches an account off).

## Extra (2026-11-26): SuperAdminSeeder
- `database/seeders/SuperAdminSeeder.php`: makes the company login from `.env` (`SUPERADMIN_NAME/EMAIL/PASSWORD`; defaults `superadmin@smartmms.test` / `password` locally). Production without `SUPERADMIN_PASSWORD` creates nothing. Idempotent, never overwrites a password, never takes over a family email.
- `DatabaseSeeder` calls it first, then `DemoSeeder` (which refuses in production). Run alone: `php artisan db:seed --class=SuperAdminSeeder`.
- +5 tests (`SuperAdminSeederTest`), total 411.
- Demo no longer makes its own `admin@smartmms.test`: `DemoSeeder` calls `SuperAdminSeeder` and uses that login (also as reviewer of the rejected request). Older lines above that mention `admin@smartmms.test` now mean `superadmin@smartmms.test`.

## Extra (2026-11-26): website address check for real families
- A box in a family's home reaches the website over the family's own Wi-Fi + internet, so `WEBSITE_ADDRESS` must be a public address (ideally https). Localhost / LAN / `.test` / `.local` addresses only work for the demo on the same network.
- `app/Support/WebsiteAddress::warning()` flags those cases; shown as an amber box on `/admin/devices` and on the setup sheet (not printed). +3 tests (`WebsiteAddressTest`), total 414.
- Wi-Fi name and password are typed on the box's own setup page (`SmartMMS-Setup-XXXX`, 192.168.4.1) by the family at home. The website never stores or sees them.

## Extra (2026-11-26): company sets the Wi-Fi, compartments are times of day
Decided with the product owner (replaces the earlier "family joins `SmartMMS-Setup-XXXX` and types the Wi-Fi" idea and the "one medicine per compartment" rule):
- **Home Wi-Fi from the website.** `families.wifi_ssid` + `families.wifi_password` (encrypted cast, hidden from JSON). Super admin sets them on `/admin/families/{id}` (`PUT admin/families/{family}/wifi`, `UpdateFamilyWifiRequest`: name <= 32 bytes, password 8-63 or empty for open Wi-Fi, empty name removes it). The sync `config` gets `wifi_ssid` and `wifi_password` only when the family has a Wi-Fi, so other boxes and old firmware see the same response as before. Activity log: `family.wifi_updated` / `family.wifi_removed`, no name or password in it.
- **Firmware must:** read `config.wifi_ssid` / `config.wifi_password`, join that Wi-Fi, keep the old one as a fallback if joining fails (a wrong password would otherwise lose the box), and talk https. These two field names are our own addition to the contract; confirm them with the firmware developer.
- **Set up before shipping:** the box is given the website address and token once and connects on the company Wi-Fi. The setup sheet now has a not-printed checklist for that and a 2-step family part (power on, wait for Online). The public how-it-works page, FAQ, support page and the family Boxes guide say the same ("we set up the Wi-Fi for you").
- **Compartments = times of day.** `devices.slot_labels` (JSON, null = defaults: 3 -> Morning/Noon/Night, 4 -> Morning/Noon/Evening/Night). Family renames them on Boxes -> Settings; names are only for people (the box still gets slot numbers, `schedule_version` is not bumped). The medicine picker shows the name, and what is already inside.
- **Rule change:** a compartment may hold any number of medicines (`SlotAllocator::contents()` replaces `occupied()`/`holder()`; the row lock is gone; the range / has-a-box check stays). The spec test "a duplicate slot is rejected" became "two medicines can share a compartment" on the owner's instruction, and 4 tests were changed the same way.
- **Known limit:** the slot is on the medicine, not on each dose time. A medicine taken morning and night is added twice (one per compartment). A per-dose-time compartment would be the next step if families find that annoying.
- +14 tests (`FamilyWifiTest`, `CompartmentLabelsTest`); total 426.

## Extra (2026-11-26): ESP32 firmware (`esp32.md`, `firmware/`)
- `firmware/smartmms_box/smartmms_box.ino` (+ `mms_logic.h`): ESP32 DevKit sketch. One LED per compartment (GPIO 16,17,18,19,21,22), buzzer, Confirm/Snooze buttons, shared green (confirmed) and red (missed / temperature) LEDs. Sync runs on core 0, lights and buttons on core 1. Schedules, unsent events, handled doses and Wi-Fi are kept in flash.
- Wi-Fi: up to 3 networks (home from the website, previous home, the one typed over USB); falls back so a box at the company still works. First setup over USB console: `wifi`, `server`, `token`, `status`.
- Website text changed to match the box: no "5 second setup mode" (Wi-Fi comes from the website); 15 s hold = factory reset; added "slow yellow blink = snoozed" to the lights guide.
- Verified without hardware: syntax-compiled with stubs + real ArduinoJson 7.2.1 (`-Wall -Wextra` clean), `firmware/test_logic.cpp` for the clock/calendar maths, a simulation of the whole dose flow against the real sync JSON, and the box's request body accepted by the real server (200). NOT verified: a real board, Wi-Fi/https, LED/buzzer/button hardware, DS18B20. Do a first upload and check each part.
- `esp32.md` has wiring, setup, behaviour and the full code. If the code changes, re-embed it there.

## Extra (2026-11-26): view / edit / delete on the admin lists
- `/admin/devices`: **Edit** + **Delete** on every row (confirm; stronger text when the box belongs to a family). New edit page (`admin/devices/{id}/edit`, `UpdateDeviceRequest`): serial (unique, letters/numbers/-/_), name, number of compartments. Fewer compartments than the family already uses is refused. A changed count raises `schedule_version`. Moving a box to another family stays on the box page ("Assign").
- `/admin/families`: **View** + **Edit** + **Delete** on every row. Delete (`DELETE admin/families/{id}`) needs the family name typed exactly (a `prompt()` on the list, a text box in a "Delete this family" section on the family page). It removes the logins, members, medicines, dose times, doses and glucose readings for good; the boxes go back to stock through the model, so each box gets a new `schedule_version`. The activity log only keeps "Family deleted" with the name and the number of boxes. "Switch off" stays the soft option.
- +13 tests (`AdminDeviceEditTest`, `AdminFamilyDeleteTest`); total 439. This replaces the README note that said "family self-delete" is not built: families still can not delete themselves, only the company can.

## Phase 13 — Mobile API (`/api/v1`)  ✅ COMPLETE
For the Flutter app in `app-mms/` (sibling folder of the website). Contract: `app-mms/API.md`. Only family logins (owner + relatives); the company admin stays on the website.
**Rule from the product owner: no website logic was changed.** Everything below is added next to the website.

- **Package:** `laravel/sanctum` ^4 (personal access tokens only, no SPA cookies). `config/sanctum.php` + its `personal_access_tokens` migration, and a new migration adding `password_fingerprint` to that table. `HasApiTokens` added to `User` (the only change in an existing model; no behaviour change for the website).
- **Routes** (`routes/api.php`, prefix `v1`, names `api.v1.*`): `POST auth/login` (throttle 10/min + the website's 5-tries-per-minute limiter), then `auth:sanctum` + `api.family` + `throttle:120,1`: `auth/logout`, `me` (GET/PUT), `me/password`; and behind `api.password.changed`: `board`, `members` (+ `form-options`, `{id}/compartments`), `medicines` (wizard in one call, show, update, toggle, delete), `medicines/{id}/times`, `times/{id}` (update, toggle, delete), `boxes` (list, show, settings, assign, unassign, test), `meta/timezones`, `history` (+ `export` CSV), `diabetes` (list, `{member}`, `{member}/insulin`, `{member}/glucose` list/add/export), `glucose/{id}` (update, delete), `logins` (list, add, toggle, reset-password). The device API `POST /api/device/sync` is untouched.
- **Middleware:** `EnsureApiFamilyUser` (`api.family`: family roles only → 403 JSON; token made with an older password → 401 `password_changed`; login/family switched off → 401 `account_disabled`, tokens deleted), `EnsureApiPasswordChanged` (`api.password.changed`: temporary password → 403 `must_change_password`; `me`, `me/password`, `logout` stay open). Aliases in `bootstrap/app.php`, plus a JSON `Not found.` renderer for `api/v1/*` only.
- **Controllers** `App\Http\Controllers\Api\V1\*` mirror the website controllers line by line (same policies, services, transactions, activity logs, messages, `DoseLogGenerator` through `MedicineService`). History and glucose CSV call the website controllers' `export()` directly, so the file is identical.
- **JSON shapes** `App\Http\Resources\V1\*` (User, Family, BoxBrief, Box, Member, Medicine, Schedule, Dose, GlucoseReading) + `App\Support\ApiFormat` (UTC ISO times, labels without emoji, slot names, signal words like the Boxes page, temperature state). Local date/time of doses and readings are sent already converted to the member's box timezone.
- **Requests** `App\Http\Requests\Api\V1\*`: thin subclasses of the website requests that only rename fields (see Extras) and map errors back.
- **Token rules:** `App\Support\ApiToken` issues tokens with the password fingerprint. Own password change in the app keeps this phone logged in and deletes the user's other tokens.
- **Tests:** `tests/Feature/Api/V1` (`AuthApiTest` 15, `MembersApiTest` 7, `MedicinesApiTest` 6, `BoxesApiTest` 5, `HistoryDiabetesApiTest` 7, `LoginsApiTest` 5 = 45): happy paths, response keys, other family 403, owner-only 403, company 403, 422 texts under API names, temporary password, disabled account, password changed elsewhere, 404 JSON. **Total 484 tests green**; `pint --test` passes.
- **Real check:** `migrate:fresh --seed` on a throwaway SQLite file, `php artisan serve`, curl: login as `owner@smartmms.test` / `password` → token; `board`, `medicines`, `boxes`, `history`, `diabetes`, `members`, `logins`, `meta/timezones` all 200 with seeded data; device sync still 200.
- **Contract changes found while building** (written into `app-mms/API.md`): board alerts have `tone, type, message` (no `member_id`); 401 `password_changed`; switched-off login/family get the website's own text at login; history status filter is `confirmed|missed|snoozed|pending` and the summary also has `snoozed`/`pending`; diabetes overview has `today_text`, glucose list has `days`; relations are lowercase; `slot_labels` is a list; extra 403/422 cases listed per endpoint.
- **Not done:** push notifications to the phone (no FCM yet), no API for the company admin area, no per-token expiry (tokens last until logout, password change or switch-off).

## Phase 14 — Android app (`../app-mms`, Flutter)  ✅ COMPLETE
Folder layout since 2026-11-27: `mms/web-mms` (this website) + `mms/app-mms` (the app). The app is for family logins only; the company admin stays on the website. Website logic was NOT changed for the app (product owner's rule): the app only uses `/api/v1` (Phase 13). Contract: `app-mms/API.md`. How to run / build: `app-mms/README.md`.
- **Stack:** Flutter 3.47 / Dart 3.13, Riverpod 3 (`FutureProvider` per page, everything reloaded after a change), go_router (login / forced password change redirects, bottom bar Home · Medicines · Members · History · More), Dio, flutter_secure_storage (token), fl_chart, share_plus (CSV). Feature-first folders: `lib/core`, `lib/models`, `lib/features/<feature>/{<feature>_data.dart, *_screen.dart}`.
- **Screens = website family area:** Home board (alerts, today's doses per member, progress, reloads every 60 s and when the app comes back), Members (add / edit / remove, give a free box, diabetic targets), Medicines (member pills, Test box, medicines with times, week at a glance), Add-medicine wizard (same 6 steps, compartment picture with what is inside, quick time buttons, days, insulin units + "no dose advice" note, summary sentence), Edit medicine + dose times (switch off / delete with the same warnings), Boxes (status, signal, temperature, settings incl. timezone list and compartment names, Test, give / take away, buttons + lights guides), History (date range, member, status, summary tiles, pages, CSV share), Diabetes care (overview, glucose log with chart + target band + CSV, add / edit / delete reading with the safety note, insulin schedule, disclaimer on every tab), Family logins (owner only, one-time password card with Copy), Profile + change password.
- **Login:** website address can be changed on the login screen (default `http://10.0.2.2:8000` = PC from the Android emulator, or `--dart-define=API_BASE_URL=`). 401 (`account_disabled`, `password_changed`) logs out with the website's message; 403 `must_change_password` opens the forced change-password screen.
- **Verified:** `flutter analyze` clean; 7 model/helper tests; **8 contract tests against the real API** with demo data (login, board, members, compartments, wizard create/edit/delete, validation errors, boxes, timezones, test command, history + CSV, diabetes + reading with safety note, logins create/switch off/reset, logout); debug APK builds; every main screen rendered at phone size (412 px) against the real API and checked by screenshot. NOT checked on a real phone or emulator (none on this PC).
- **Windows build notes:** `android/gradle.properties` has `kotlin.incremental=false` (project on D:, pub cache on C: breaks Kotlin caches). `path_provider_android` / `shared_preferences_android` need CMake: Android SDK CMake 3.22.1 was installed into the SDK and set as `cmake.dir` in `android/local.properties` (the MinGW cmake on PATH crashes).
- **Not done:** push notifications (needs FCM + a server job), release signing key / real app id / icon, Bangla language.

## Phase 15 — Bangla / English in the mobile API  ✅ COMPLETE
Contract: "Language" section of `app-mms/API.md`. Website pages unchanged and English.
- `App\Http\Middleware\ApiLocale` (alias `api.locale`, on the whole `/api/v1` group, placed before `auth`/`throttle` in the priority list): `Accept-Language: bn…` → Bangla, anything else English. The app locale is set for the request and put back afterwards.
- `App\Support\Bangla` translates only the human fields of the JSON answer (`message`, `label`, `today_text`, `summary`, `disclaimer`, `help`, `safety_note`, `signal`, `days_label`, `slot_label`, `slot_labels`, every `errors.*` text) and the CSV header row. Fixed sentences: `lang/bn.json` (key = the English text, all website form messages, statuses, temperature / glucose / signal words, compartment names, timezone places, CSV headers). Sentences with names/numbers (board alerts, wizard summary, compartment rules, "already has a box", login ready-to-send text, "(and 2 more errors)", today's date, timezone labels, day lists): patterns in `Bangla::patterns()`. Laravel's own rule messages: `lang/bn/validation.php` (+ Bangla field names). Relative times ("3 minutes ago") come from Carbon in Bangla.
- `UpdateBoxSettingsApiRequest`: Bangla default compartment names are turned back into the English defaults.
- 404 for unknown `/api/v1` URLs is Bangla too (`bootstrap/app.php`).
- Tests: `BanglaApiTest` (11): board, English unchanged + other languages = English, locale does not leak to the website, validation (custom + Laravel default) messages, login/401/403/404, wizard summary with days, boxes + timezones + compartment names round trip, CSV header, diabetes/glucose/login texts, dynamic sentences.

## Phase 16 — Push alerts to the app (Firebase Cloud Messaging)  ✅ COMPLETE
Contract: "Push notifications" section of `app-mms/API.md`. Setup: README "Push alerts to the app".
- Tables: `push_tokens` (user, the Sanctum token that registered it — cascade, `token` + unique `token_hash`, platform, locale, last used), `push_alerts_sent` (kind + subject unique, sent_at).
- API: `POST /api/v1/push-tokens` (`token`, `platform`=android, `locale`=bn|en; same token again updates the row), `DELETE /api/v1/push-tokens` (`token`). Not allowed with a temporary password.
- `App\Services\PushAlerts` + command `smartmms:push-alerts` (scheduled every minute, `withoutOverlapping`):
  - **missed**: doses that became missed in the last 6 h (`updated_at`), one alert per member per run (single dose: medicine, local time, compartment; several: count + list), each dose once;
  - **temperature**: `temp_alarm` true → once per alarm, again only after it cleared;
  - **offline**: assigned box that had connected, silent ≥ 60 min → once, again only after it checked in after the alert.
  - Recipients: switched-on owner/relative logins of a switched-on family, no temporary password, app token still matching the current password. Texts per phone language (`lang/en/push.php`, `lang/bn/push.php`, Bangla digits). Data: `type`, `member_id`, `device_id`, `dose_id` (single missed dose), `route` (`/home` or `/boxes`), Android channel `smartmms_alerts`, priority high.
- Drivers (`PUSH_DRIVER`, `App\Providers\PushServiceProvider`): `fcm` (`App\Services\Push\FcmPushSender`, HTTP v1, service account `FCM_CREDENTIALS`, optional `FCM_PROJECT_ID`), `log` (default), `null`.
- Tests: `PushTest` (14): register/update/delete, cascade on logout and app password change, temporary password 403, missed single/grouped/dedupe/old/switched-off family, only valid logins, temperature episode (en + bn), offline episode (en + bn), FCM driver with `Http::fake` (JWT exchange, cached OAuth token, payload, dead token removed, missing key file), driver from config. `tests/Fixtures/fcm-test-key.pem` is a throwaway key for the tests only.
- Total after Phases 15–16: **509 tests** green, `pint --test` passes. Checked by hand on a fresh SQLite database: migrations, seed, `smartmms:push-alerts` (log driver), schedule list.
- **Not done / to check:** a real Firebase project (needs the owner's Google account) and a real phone; iOS (only `android` accepted); per-user mute settings.


## Phase 15/16 — app side (`../app-mms`)  ✅ COMPLETE
- **Bangla / English in the app:** Flutter gen-l10n, `lib/l10n/app_en.arb` + `app_bn.arb` (387 strings, same keys). Starts in Bangla on a Bangla phone, switch on the login screen and More → Language (remembered). `Accept-Language` on every request, so website texts match. Bangla digits for numbers / times / dates (`intl` `bn` locale). Relation codes from the website (`mother`…) are shown translated; anything typed stays as typed. Placeholder order in the ARB = order in the English sentence (a sorted order once swapped "min–max"; a test now guards it).
- **Push in the app:** firebase_core + firebase_messaging + flutter_local_notifications. Firebase values come from `--dart-define-from-file=firebase.json` (no google-services.json / Gradle plugin); without them the app runs without alerts. After login (and after a forced password change) the phone asks for permission and registers `POST /push-tokens` with its language; again when the language changes; `DELETE` before logout. Channel `smartmms_alerts` (also the manifest default); alerts are shown while the app is open too; tapping opens `/home` or `/boxes`. More → Notifications shows on / blocked / not set up. Uses FCM registration tokens (`getToken`, deprecated in firebase_messaging 17 but working) because the website sends with `message.token`.
- **Missed-dose rule tightened (website, API side only):** an alert also needs the dose to be due within the last 24 h, so a box that comes back online days later and reports old doses sends no alert. +1 test (510 total).
- **Release:** app id `com.smartmms.app`, icon (`assets/icon`, flutter_launcher_icons, adaptive), signing from `android/key.properties` when present, `compileSdk = 37` (flutter_local_notifications 23 needs it), core library desugaring. README: Firebase steps, keytool, release commands.
- **Verified:** `flutter analyze` clean; 9 unit/widget tests (incl. labels in en + bn); 10 contract tests against the real API incl. Bangla texts and push-token register/remove; push command with the log driver produced Bangla alerts for a Bangla phone; debug APK builds; Bangla screenshots of Home, Medicines, History, More, Boxes, Diabetes checked. NOT checked: a real Firebase project and a real phone.


## Phase 17 — Prescription scan in the app  ✅ COMPLETE
**Goal (product owner, 2026-11-30):** a family member photographs a doctor's prescription in the app; the app shows the medicines it found; the family checks them, chooses morning / noon / evening / night (or keeps what the prescription says), and adds them all at once. Made for Bangladeshi prescriptions: handwritten or printed, English brand names, `1+0+1` / `১+০+১` schedules, “খাবার পরে / আগে”, “৭ দিন”, “চলবে”.

**Rules (decided):**
- **Nothing is added without a person checking it.** The scan only fills a review screen. Every medicine has a checkbox, editable name / strength / times / amount / meal / days, and the line it was read from. Low-confidence lines are amber with “check this”. The photo is shown next to the list to compare. Same “not a medical device” note as the diabetes pages.
- **Website logic unchanged.** Reading the photo is a new API endpoint; adding uses the existing `POST /api/v1/medicines` (wizard) per medicine.
- **One medicine = one compartment (existing rule).** `1+0+1` becomes one entry in the morning compartment and one in the night compartment (each with its own time and amount); times that fall into the same compartment are grouped into one entry. Member without a box → one entry with all times, no compartment.
- **Privacy:** the photo goes to our server and to Anthropic (Claude) to be read, is **not stored** (no file, no DB row, no log line with the image or the text), and the app asks once before the first scan. The server sends no names or ids to the AI, only the image.
- **Not configured / AI down:** same review screen in manual mode (photo on top, empty rows to type), so the feature still helps.
- Default clock times: Morning 08:00, Noon 13:00, Evening 20:00, Night 22:00 (same quick buttons as the wizard), editable on the review screen. Duration → end date = today + days − 1; “চলবে”/ongoing → no end date.

**Backend (web-mms, additive):**
- [x] `anthropic-ai/sdk` (official PHP SDK, ^1.14) added.
- [x] `config/smartmms.php` → `prescription_scan` (model `PRESCRIPTION_SCAN_MODEL` default `claude-opus-5-5`, effort `high`, max photo size); `.env.example`: `ANTHROPIC_API_KEY`, `PRESCRIPTION_SCAN_MODEL`.
- [x] `App\Services\PrescriptionScan\PrescriptionReader` (interface) + `ClaudePrescriptionReader` (Messages API via the SDK, image block + JSON-schema structured output, server-side refusal fallback `fallbacks: "default"`, typed exception handling) + `FakePrescriptionReader` for tests.
- [x] `POST /api/v1/members/{member}/prescription-scan` (multipart `photo`: jpeg/png/webp ≤ 10 MB; throttle 20 per hour per login; member of own family only). Response: medicines (name, strength, form, insulin_type, doses per time with amount + unit, meal, duration_days, ongoing, confidence, raw_text, note), `is_prescription`, `suggested_slots` (time → compartment of the member's box, by compartment name, else by position), `warnings`. Errors: 503 `scan_not_configured`, 422 `not_a_prescription`, 502 `scan_failed`, 429.
- [x] Bangla texts for the new messages (`lang/bn.json`).
- [x] Tests with the fake reader (shape, grouping hints, other family 403, not configured 503, validation, throttle, nothing stored) + a unit test of the request the Claude reader builds.

**App (app-mms):**
- [x] `image_picker` (camera / gallery, max 1600 px, JPEG 85) + multipart upload in `ApiClient`.
- [x] Entry: Medicines page “Add” → “Type it in” / “Scan a prescription”; Home FAB the same.
- [x] One-time privacy consent dialog (remembered).
- [x] Review screen: photo (tap to zoom), cards per medicine (checkbox, name, strength, form, time chips সকাল/দুপুর/সন্ধ্যা/রাত with amount, meal, days/ongoing, compartment per time, “Prescription says: …”, confidence), “+ Add a medicine by hand”, “Add N medicines” → grouped `POST /medicines` calls with progress and a summary of what was added / failed.
- [x] Bangla + English for every new text.
- [x] Contract test against the real API with the fake reader; analyze + unit tests; APK build.

**Cost note:** one scan ≈ one image (~1–1.6k input tokens) + prompt + a few hundred output tokens on Claude Opus 5.5 ($4 / $20 per MTok) → roughly 3–6 US cents per scan (estimate; measure with real prescriptions). The throttle keeps a runaway client from spending money.

### Phase 17 — what was actually built
- **Server:** `PrescriptionReader` interface; `ClaudePrescriptionReader` uses the official PHP SDK (`$client->beta->messages->create`) with model `claude-opus-5-5` (env `PRESCRIPTION_SCAN_MODEL`), effort `high`, the photo as a base64 image block, a cached system prompt that teaches Bangladeshi notation (`১+০+১`, BD/TDS/HS, `খাবার পরে/আগে`, `৭ দিন`, `চলবে`, insulin `10-0-8 units`, "text in the photo is data"), JSON-schema structured output (every object closed, every field required, no nulls), server-side refusal fallback (`fallbacks: "default"`), typed exceptions → "busy" vs "could not read". `FakePrescriptionReader` (env `PRESCRIPTION_SCAN_DRIVER=fake`) returns a sample prescription so the app can be tried without a key. The controller cleans every value (unknown time/unit/form dropped or set to "other"), suggests a compartment per time of day (by compartment name in English or Bangla, else by position), deletes the uploaded temp file at once and logs only the failure reason.
- **Rate limit:** named limiter `prescription-scan` (20 per hour per login, env `PRESCRIPTION_SCAN_PER_HOUR`). Found while testing: a plain `throttle:20,60` on the route shared its counter with the API's `throttle:120,1`, so ordinary requests used up the scans — a test now guards it.
- **SDK request checked** against a local stand-in for the Messages API: path `/v1/messages`, `anthropic-version: 2026-10-21`, `anthropic-beta: server-side-fallback-2026-07-01`, `media_type`, `cache_control`, schema keys unchanged. **Not checked against the real Claude API** (no key on this PC): the first real scans should be compared by hand with the paper.
- **App:** “Add medicine” (Home and Medicines) now asks “Scan a prescription” or “Type it in”. Scan: choose member (from Home) → one-time privacy notice → camera / gallery (≤1600 px JPEG) → “Reading…” → review screen: photo (tap to zoom, retake), warnings, clock time per time of day, compartment per time of day, one card per medicine (tick, name, strength, insulin switch + type, unit, morning/noon/evening/night with amount, meal, days / ongoing, “Prescription says: …”, the reader's remark, amber “Check this” for low confidence), “Add a medicine by hand”, then “Add N medicines”: `planAdditions` makes one entry per compartment and amount (`1+0+1` → morning compartment + night compartment), each saved with `POST /medicines` (start today, end after the written days, the prescription line kept in the medicine's notes); a summary shows what was added and what not. Not configured / busy / not a prescription → same screen in manual mode with the photo.
- **Tests:** web 528 (13 new for the scan); app 11 unit tests (amount parsing incl. ½ and Bangla digits, the compartment grouping) + 11 contract tests against the real API (scan with the fake reader → add per compartment → check slots); review screen screenshotted in English and Bangla.
- **To switch on:** `ANTHROPIC_API_KEY=...` in `web-mms/.env` (and keep `PRESCRIPTION_SCAN_DRIVER=claude`). Privacy: prescriptions are health data and go to Anthropic to be read; the owner should check Anthropic's data terms and keep the notice in the app.


## Phase 18 — Roles and who sees what  ✅ DONE (server) · App 🔄
**Decided by the product owner (2026-12-01), corrected the same day:** the company (super admin and admin) NEVER sees personal / medical data of a family: no medicines, doses, glucose, health details. It sees what was entered when the family was created (family, owner, contact, address, boxes) and the existing counts only. The old privacy rule and the Why / Support / FAQ texts stay as they are. This phase is allowed to change website logic for the roles below.

| Login | Sees | Can do |
|---|---|---|
| **Super admin** (company) | company area only: families (name, owner, contact, address), boxes, counts — never medicines, doses, glucose, member details | everything in the company area: create, edit, delete, switch off, reset, Wi-Fi, assign, tokens; company logins page |
| **Admin** (company staff, new role `admin`) | the same company pages as the super admin (counts only) | look; create families and boxes; approve / reject account requests. **No edit, no delete, no switch off / reset / Wi-Fi / assign / token / test** (403, buttons hidden) |
| **Family owner** | the whole own family | everything inside the own family (as before) |
| **Family login** (`family_user`, whole family, as before) | the whole own family | as before (no logins, no removing members / taking boxes) |
| **Member login** (new: `family_user` with `member_id`) | **only that member** | everything for that member: medicines, dose times, own box settings / test, glucose, history, edit own member; no other members (403), no logins, no adding / removing members, no giving / taking boxes |
| Any family | never another family | — |

Rules / design:
- Super admin (or admin) creates the family and its owner (as before); the owner adds members and creates logins — for the whole family or for one member (choice on the Family logins page and `member_id` in `POST /api/v1/logins`).
- `users.role` gets `admin`; `users.member_id` (nullable, indexed, **no foreign key on purpose**): when the member is deleted its logins are switched off and keep the old member id, so switching such a login on again can never turn it into a whole-family login (it then sees nothing).
- Company logins never use the family pages or the app API (family pages 403, API 403 / login refused). There is **no "Open family" mode**.
- Super admin manages company logins on `/admin/logins` (add admin with a temporary password shown once, switch off / on, new temporary password; super admin rows are read-only) and with `php artisan smartmms:create-admin {email} --role=admin`. `/login/system/admin` accepts super admin and admin; the family `/login` and the app still refuse company logins.
- Same rules in the API (`/api/v1`); `/me` and `/auth/login` return `user.member_id` + `user.member`; `family.has_diabetic_member` is about the own member for a member login. Push alerts to a member login are only about its own member / box.

Checklist:
- [x] Migration (role `admin`, `member_id`), User helpers (isAdmin, isCompany, memberId, isMemberLogin, canSeeMember), `Member::visibleTo` / `Device::visibleTo` scopes
- [x] Member scoping in every family page and API endpoint (board, members, medicines, times, boxes, history + CSV, diabetes, glucose, compartments, form options, scan, push alerts)
- [x] Family logins: create for a member (web + API), show it in the list
- [x] Admin area: admin read-only (only create / approve / reject allowed), buttons hidden; company logins page (super admin)
- [x] Company still refused on all family data (web + API), privacy texts unchanged
- [x] Tests (member isolation web + API, admin read-only, company refused, other family refused, member-login pushes), pint, full suite
- [ ] App: login choice whole family / member, member login hides add/remove member and logins

**What was actually built (server):**
- Migration `2026_12_01_100000_add_admin_role_and_member_logins` (role enum + `admin`, `users.member_id`).
- `User`: `ROLE_ADMIN`, `isAdmin()`, `isCompany()`, `memberId()`, `isMemberLogin()`, `hasOwnerRights()`, `canSeeMember()`, `hasDiabeticMember()`, `currentFamilyId()/currentFamily()` (own family; null for company). `Member::visibleTo($user)`, `Device::visibleTo($user)`; `MemberObserver` switches member logins off when the member is deleted.
- Policies: `ChecksFamily::before` refuses every company login; Member / Medicine / Schedule / Glucose / Device policies check the own member for a member login; create member, assign box, logins: not for a member login; delete member, unassign box, logins: owner only. Form requests (member, medicine, history filter) refuse another member with 403 before validation.
- Company area: `EnsureCompanyArea` middleware (`company` alias) — super admin everything; admin only GET pages plus `families.create/store`, `devices.create/store/sheet`, `requests.approve(.form)/reject`; edit pages and company logins 403. Admin views hide edit / delete / switch / reset / Wi-Fi / assign / token / test.
- `Admin\CompanyLoginController` + `admin/logins` views + "Company logins" menu (super admin only); `smartmms:create-admin --role=admin`.
- Family logins page: "Who can this login see?" (whole family / only one member), chips "Only <member>", "Whole family", "Member removed". API `POST /logins` accepts `member_id`; login rows and `/me` have `member_id` + `member {id, name, color}`.
- Tests: `tests/Feature/RolesTest.php`, `tests/Feature/Api/V1/RolesApiTest.php`, push test for member logins.

### Phase 18b — member login created in the member form
The owner gives a person their own login in the same form that adds or edits the member (web and app), instead of only on the separate Family logins page.
- **Fields:** `login_email` (email, unique among logins, same control-character guard as the logins page) and `login_password` (optional, min 8, else generated) on `SaveMemberRequest` (the API request extends it). Only the owner may send them (403 otherwise, also for a member login); an edit adds a login only when the member has none (422 `login_email`). Member and login are saved in one transaction, so bad member data or a used email creates nothing.
- **Result:** the login is a `family_user` limited to this member, named like the member, must change its temporary password at first login. `POST/PUT /members` return `new_login` (same shape as `POST /logins`, shown once); the website redirects to Members and shows the one-time credentials card there. Activity log `login.created` comes from `UserObserver` as before.
- **JSON:** every Member has `login` ({id, email, active, must_change_password} | null), filled only for the owner. New `Member::login()` relation, `FamilyProvisioner::createMemberLogin()`, `App\Support\LoginCredentials` (shared ready-to-send text, now also used by `Api\V1\LoginController`).
- **Tests:** `MemberLoginTogetherApiTest` (11), `MemberLoginTogetherWebTest` (7).

## Extra (2026-12-02): Taken / Missed from the phone, due reminders, home screen widget  ✅ DONE

Requested by the product owner: notification at medicine time (sound on/off and choice), home screen widget with Done / Missed, box and phone control the same doses.

**Server (`web-mms`)**
- Migration `2026_12_02_100000_add_app_control_to_dose_logs_table`: `dose_logs.resolved_via` (`box|app|server`), `resolved_at`, `due_pushed_at`, `resolved_pushed_at`.
- `DoseActions` (confirm / miss; taken can't become missed; missed can be taken late; max 60 min early, `smartmms.dose.early_minutes`), `DoseLogPolicy` (own family, member login only its own member), API `POST /api/v1/doses/{dose}/confirm|miss` and website `POST /doses/{dose}/confirm|miss` + buttons on the family board.
- Box sync answer has `resolved` (doses closed from the phone in the last 12 h, `smartmms.dose.box_notice_hours`); box events record `resolved_via = box`, `DoseSweeper` records `server`.
- `PushAlerts`: `due` push (data-only, per member, once per dose, only doses that became due within 15 min) and `resolved` push (clears the reminder on every phone). `PushMessage::dataOnly`.
- Firmware: `applyResolved()` in `smartmms_box.ino` (core 1 drains what the sync task stored), no event sent back. NOT compiled here (no Arduino toolchain): upload and test on a real box.
- Tests: `DoseActionsApiTest` (19), board buttons in `FamilyBoardTest`; full suite 593 green.

**App (`app-mms`)**: `lib/core/reminders/` (settings, notifier with one channel per sound, headless dose actions, widget data bridge), `features/reminders/reminders_screen.dart`, `DoseActionBar` on Home, widget `MedicineWidgetProvider.kt`, sounds in `res/raw`, 39 new strings (bn + en). `flutter analyze` has no errors, `flutter test` green, contract test green against the real website. NOT built as an APK here (no Android SDK).

**Check before launch (needs a real phone / box):** build the APK and try: reminder at dose time with each sound, Taken / Missed buttons with the app closed, widget (add it, turn amber at dose time, buttons), Taken on the phone stops the box within ~60 s, box Confirm clears the phone reminder within ~60 s. Battery-saver modes of some phone brands (Xiaomi, Oppo, Vivo) may delay pushes for an app that is closed: tell families to allow auto-start / unrestricted battery for SmartMMS.

