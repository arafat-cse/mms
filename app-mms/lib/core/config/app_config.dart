import 'package:flutter/foundation.dart';

/// Build-time settings.
///
/// The website address is built into the app: families only type their email and password.
/// Release: `flutter build apk --release --dart-define-from-file=firebase.json` with
/// `"API_BASE_URL": "https://your-smartmms-website.com"` in that file (or `--dart-define=API_BASE_URL=...`).
class AppConfig {
  AppConfig._();

  /// The website address (without `/api/v1`). Debug default: the PC seen from the Android emulator.
  static const String defaultServer = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// True when the build was given a real website address.
  static const bool hasBuiltInServer = bool.hasEnvironment('API_BASE_URL');

  /// Only debug / profile builds (the developer's own testing against a PC) may change the address.
  /// The real app always uses [defaultServer].
  static bool get serverEditable => !kReleaseMode;

  /// A release build made without API_BASE_URL cannot reach any real website.
  static bool get missingServer => kReleaseMode && !hasBuiltInServer;

  static const String apiPrefix = '/api/v1';

  static const String appName = 'SmartMMS';

  /// The board reloads itself this often while it is open (same as the website).
  static const Duration boardRefresh = Duration(seconds: 60);
}
