import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers.dart';

/// The two app languages. Bangladesh: Bangla and English.
const supportedLanguages = ['en', 'bn'];

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// App language: the saved choice, else the phone's language (Bangla phone → Bangla).
/// The API gets the same language through `Accept-Language`, so texts from the website match.
class LocaleController extends Notifier<Locale> {
  static const _key = 'smartmms_locale';

  @override
  Locale build() {
    final phone = PlatformDispatcher.instance.locale.languageCode;
    final initial = Locale(phone == 'bn' ? 'bn' : 'en');
    _apply(initial.languageCode);
    Future.microtask(_loadSaved);
    return initial;
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null && supportedLanguages.contains(saved) && saved != state.languageCode) {
      state = Locale(saved);
      _apply(saved);
    }
  }

  Future<void> setLanguage(String code) async {
    if (!supportedLanguages.contains(code)) return;
    state = Locale(code);
    _apply(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }

  void _apply(String code) => ref.read(apiClientProvider).language = code;
}
