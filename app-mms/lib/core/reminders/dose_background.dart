import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../storage/session_storage.dart';
import 'dose_notifier.dart';
import 'widget_updater.dart';

/// Work that must run without the app screen: the notification buttons (Taken / Missed), the widget
/// buttons and a push that arrives while the app is closed. It has no Riverpod and no BuildContext:
/// it reads the saved login and language itself and talks to the website directly.
class DoseBackground {
  DoseBackground._();

  /// The language the family chose in the app (else the phone's).
  static Future<Locale> savedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final saved = prefs.getString('smartmms_locale');
    if (saved == 'bn' || saved == 'en') return Locale(saved!);
    return Locale(PlatformDispatcher.instance.locale.languageCode == 'bn' ? 'bn' : 'en');
  }

  /// An API client with the saved login, or null when nobody is logged in.
  static Future<ApiClient?> client() async {
    final storage = SessionStorage();
    final token = await storage.readToken();
    if (token == null) return null;
    final locale = await savedLocale();
    return ApiClient()
      ..configure(server: await storage.readServer(), token: token)
      ..language = locale.languageCode;
  }

  /// "Taken" or "Missed" for these doses, exactly like pressing the box button. The website tells the
  /// box at its next check-in. Returns false when something could not be saved.
  static Future<bool> apply(List<int> doseIds, {required bool taken}) async {
    final api = await client();
    if (api == null) return false;

    var allSaved = true;
    for (final id in doseIds) {
      try {
        await api.post('/doses/$id/${taken ? 'confirm' : 'miss'}');
      } on ApiException catch (e) {
        // 422: already closed (the box or another phone was faster, or "taken" cannot become "missed").
        if (e.statusCode != 422) allSaved = false;
      } catch (e) {
        debugPrint('Dose action failed: $e');
        allSaved = false;
      }
    }

    await refresh(api);
    return allSaved;
  }

  /// Loads today's doses and updates the widget and the notifications on the screen.
  static Future<void> refresh([ApiClient? existing]) async {
    final api = existing ?? await client();
    if (api == null) return;
    try {
      final board = Board.fromJson(asJson(await api.get('/board')));
      await afterBoardLoaded(board, await savedLocale());
    } catch (e) {
      debugPrint('Widget refresh failed: $e');
    }
  }

  /// Called with every fresh board (app open, push, button press).
  static Future<void> afterBoardLoaded(Board board, Locale locale) async {
    final AppLocalizations l = lookupAppLocalizations(locale);
    await WidgetUpdater.update(board, l, locale.languageCode);
    await DoseNotifier.clearClosed(board);
  }
}
