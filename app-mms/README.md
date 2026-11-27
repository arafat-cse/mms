# SmartMMS Android app (`app-mms`)

Flutter app for **family logins** (owner and relatives). It has the same features as the family area of
the website (`../web-mms`) and talks to it through the JSON API `/api/v1` ([API.md](API.md)).
The company admin area stays on the website.

| App screen | Website page |
|---|---|
| Home: today's doses per member, alerts, refresh every minute | `/dashboard` |
| Medicines: per member, Test box, week at a glance | `/medicines` |
| Add medicine wizard (6 steps: who, medicine, compartment, times, days and dose, check) | `/medicines/create` |
| Edit medicine, dose times (add / edit / switch off / delete) | `/medicines/{id}/edit`, `/times/{id}/edit` |
| Members: add / edit / remove, give a box | `/members` |
| History: filters, summary, CSV share | `/history` |
| More → Boxes: status, settings, compartment names, test, give / take away, guides | `/boxes` |
| More → Diabetes care: overview, glucose log + chart + CSV, insulin schedule | `/diabetes` |
| More → Family logins (owner only) | `/logins` |
| More → Profile, change password (forced while a temporary password is used) | `/profile` |

## Folder layout

```
lib/
  main.dart, app.dart          app start, theme, router
  core/
    config/                    default website address (--dart-define=API_BASE_URL)
    network/                   ApiClient (Dio), ApiException (field errors)
    storage/                   token in encrypted storage, website address
    router/                    go_router: login redirect, bottom bar, full-screen pages
    theme/                     website colours (#003366 / #006699), status tones
    utils/                     labels (same words as the website), CSV share
    widgets/                   status chip, compartment chip, dose row, dialogs …
    providers.dart, refresh.dart
  models/                      JSON models exactly as in API.md
  features/<feature>/
    <feature>_data.dart        repository + Riverpod providers
    *_screen.dart              screens
test/
  widget_test.dart             model / helper tests
  api_contract_test.dart       runs against a real website (see below)
```

State: Riverpod 3 (`FutureProvider` per page, reloaded after every change). Navigation: go_router.
HTTP: Dio. Token: flutter_secure_storage. Chart: fl_chart.

## Run it

1. Start the website so the phone can reach it (in `../web-mms`):
   ```
   php artisan migrate          # once: adds the API token tables
   php artisan serve --host=0.0.0.0
   ```
2. In this folder:
   ```
   flutter pub get
   flutter run                  # Android emulator: website = http://10.0.2.2:8000 (default)
   ```
   On a real phone on the same Wi-Fi, open "Website address" on the login screen and type the PC's
   address, e.g. `http://192.168.0.10:8000`.
3. Demo login (after `php artisan migrate --seed`): `owner@smartmms.test` / `password`.

Plain `http://` works only in **debug** builds (`android/app/src/debug/AndroidManifest.xml`).
Release builds need the website on **https**.

## Release build

```
flutter build apk --release --dart-define=API_BASE_URL=https://your-smartmms-website.com
```
Before publishing: set a real `applicationId` and signing key in `android/app/build.gradle.kts`
(it uses the debug key now), and an app icon.

## Tests

```
flutter analyze
flutter test test/widget_test.dart
```

Contract test against a real website with demo data. Use a **throwaway database**, the test adds and
deletes data:
```
# in ../web-mms (SQLite file instead of MySQL)
set DB_CONNECTION=sqlite& set DB_DATABASE=C:\temp\apitest.sqlite& php artisan migrate:fresh --seed& php artisan serve --port=8765
# here
flutter test test/api_contract_test.dart --dart-define=API_TEST_SERVER=http://127.0.0.1:8765
```

## Not in this version

Push notifications (a missed dose is shown on Home when the app is opened), the company admin area,
languages other than English.
