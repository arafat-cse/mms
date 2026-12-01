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
| More → Language (বাংলা / English), Notifications status | — (app only) |
| Home: **Taken / Missed** buttons on every due dose (and "Taken late" on a missed one) | `/dashboard` |
| More → **Medicine reminders**: reminder on/off, sound on/off, choose the sound, vibration, test reminder, home screen widget | — (app only) |
| Add medicine → **Scan a prescription**: photo → medicines read → family checks → added per compartment | — (app only) |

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
   address, e.g. `http://192.168.0.10:8000`. That field exists **only in debug builds**.
3. Demo login (after `php artisan migrate --seed`): `owner@smartmms.test` / `password`.

Plain `http://` works only in **debug** builds (`android/app/src/debug/AndroidManifest.xml`).
Release builds need the website on **https**.

## Website address (built into the app)

Families never type a website address: they log in with email + password only. The address of the
live website is put into the app when it is built:

```
# firebase.json (copy firebase.example.json)
"API_BASE_URL": "https://your-smartmms-website.com"

flutter build apk --release --dart-define-from-file=firebase.json
```

- **Release build:** always uses that address; no address field on the login screen or in Profile.
  A release build made without `API_BASE_URL` shows "made without the website address" on the login
  screen instead of trying a wrong server.
- **Debug build** (`flutter run`): default `http://10.0.2.2:8000` (the PC from the Android emulator);
  a "Website address" field on the login screen lets the developer point it at another test server.
- The website moves to a new address → build and hand out a new app version with the new `API_BASE_URL`.

## Languages (বাংলা / English)

The app is fully in **Bangla and English**. It starts in Bangla when the phone is set to Bangla,
otherwise in English; the choice is on the login screen and under More → Language and is remembered.
Every request sends `Accept-Language: bn|en`, so texts that come from the website (status labels,
alerts, error messages, summaries) arrive in the same language. Numbers and times are shown with
Bangla digits in Bangla.

Texts live in `lib/l10n/app_en.arb` and `lib/l10n/app_bn.arb` (same keys). After changing them run
`flutter gen-l10n` (also runs by itself on `flutter run` / `flutter build`).

## Push notifications (missed dose, temperature, box offline)

The website sends alerts through Firebase Cloud Messaging; every logged-in phone of the family gets
them, in the language chosen in the app. Without Firebase values the app works normally, only
without alerts (More → Notifications says "Not set up").

One-time setup:
1. https://console.firebase.google.com → **Add project** (Google Analytics not needed).
2. **Add app → Android**, package name **`com.smartmms.app`** → Register. (The
   `google-services.json` download is not needed.)
3. Project settings → General → your Android app: copy **App ID**, **Web API key**, **Project ID**;
   Cloud Messaging tab: **Sender ID**. Put them in `firebase.json` (copy `firebase.example.json`).
4. Project settings → Service accounts → **Generate new private key**: this JSON goes to the
   **website** server (see `../web-mms/README.md`, `PUSH_DRIVER=fcm`, `FCM_CREDENTIALS=`), never into the app.
5. Build / run with the values:
   ```
   flutter run --dart-define-from-file=firebase.json
   flutter build apk --release --dart-define-from-file=firebase.json
   ```
The phone asks "Allow notifications?" after login (Android 13+). Tapping an alert opens Home
(missed dose, box offline) or Boxes (temperature).

## Medicine reminders, Taken / Missed and the home screen widget

- **Reminder:** when a dose is due the website sends a *data-only* push; the app shows a notification
  with **Taken** and **Missed** buttons (they work with the app closed). Taken / Missed here is the same as the
  box button: the website tells the box at its next check-in (about a minute) and the box stops buzzing; a dose
  closed on the box clears the reminder here again.
- **Sound** (More → Medicine reminders, this phone only): reminder on/off, sound on/off, vibration, and the sound:
  phone default, alarm (loud), or the built-in chime / bell / beep (`android/app/src/main/res/raw/*.wav`). Android fixes a
  notification channel's sound when it is created, so each sound has its own channel (`smartmms_dose_<sound>_<v|q>`).
  Tapping a sound plays a test reminder. The reminder needs Firebase push (README above); without it the test
  reminder, the buttons on Home and the widget still work.
- **Widget** ("SmartMMS", 4×2, resizable): shows the medicine due now (amber card, **Taken** / **Missed** buttons), else
  the next medicine and its time, else "All done" (green, or red when something was missed). The bottom line always shows the last
  closed dose: "✔ Good: Napa taken at 08:03" or "✖ Missed: Napa (08:00)". Add it from More → Medicine reminders → *Add to home
  screen* or long-press the home screen → Widgets → SmartMMS. It is redrawn when the app loads the board, when a push
  arrives, and when a button is pressed; "due now" is decided from the dose time on the phone, so the card turns amber on time.
  Native part: `MedicineWidgetProvider.kt` + `res/layout/medicine_widget.xml`; data bridge: `home_widget` package
  (`lib/core/reminders/`).
- Logging out clears the widget and the notifications.

## Release build

1. Make the upload key once (keep the file and passwords safe, a lost key means a new app listing):
   ```
   keytool -genkey -v -keystore %USERPROFILE%\smartmms-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias smartmms
   ```
2. Create `android/key.properties` (ignored by git):
   ```
   storePassword=...
   keyPassword=...
   keyAlias=smartmms
   storeFile=C:/Users/<you>/smartmms-upload.jks
   ```
3. Build:
   ```
   flutter build apk --release --dart-define-from-file=firebase.json        # one APK
   flutter build appbundle --release --dart-define-from-file=firebase.json  # Play Store
   ```
Without `key.properties` a release build is signed with the debug key (fine for testing only).
App id: `com.smartmms.app`. Icon: `assets/icon/` (regenerate with `dart run flutter_launcher_icons`).

### Windows build notes
- `android/gradle.properties` has `kotlin.incremental=false` (project on D:, Flutter cache on C:).
- Some plugins need the **Android SDK CMake** (SDK Manager → SDK Tools → CMake). If Gradle picks
  another `cmake` from PATH and fails, set `cmake.dir=...\Android\sdk\cmake\3.22.1` in
  `android/local.properties`.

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

The company admin area (stays on the website).
