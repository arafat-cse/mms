/// Build-time settings. Override with `--dart-define=API_BASE_URL=https://smartmms.example.com`.
class AppConfig {
  AppConfig._();

  /// The website address (without `/api/v1`). The Android emulator reaches the PC as 10.0.2.2.
  static const String defaultServer = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String apiPrefix = '/api/v1';

  static const String appName = 'SmartMMS';

  /// The board reloads itself this often while it is open (same as the website).
  static const Duration boardRefresh = Duration(seconds: 60);
}
