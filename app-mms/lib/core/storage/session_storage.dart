import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Keeps the login token (encrypted) and the website address.
class SessionStorage {
  SessionStorage({FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secure;

  static const _tokenKey = 'smartmms_token';
  static const _serverKey = 'smartmms_server';

  Future<String?> readToken() => _secure.read(key: _tokenKey);

  Future<void> writeToken(String token) =>
      _secure.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _secure.delete(key: _tokenKey);

  Future<String> readServer() async {
    // The real app always talks to the website it was built for.
    if (!AppConfig.serverEditable) return AppConfig.defaultServer;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_serverKey) ?? AppConfig.defaultServer;
  }

  Future<void> writeServer(String server) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverKey, server);
  }

  /// `https://x.com/` → `https://x.com`; adds `https://` when no scheme is typed.
  static String normalizeServer(String input) {
    var s = input.trim();
    if (s.isEmpty) return AppConfig.defaultServer;
    if (!s.startsWith('http://') && !s.startsWith('https://')) {
      s = 'https://$s';
    }
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith(AppConfig.apiPrefix)) {
      s = s.substring(0, s.length - AppConfig.apiPrefix.length);
    }
    return s;
  }
}
