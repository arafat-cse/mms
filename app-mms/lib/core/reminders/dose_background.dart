import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../storage/session_storage.dart';
import 'dose_notifier.dart';
import 'local_reminders.dart';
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
      await afterBoardLoaded(board, await savedLocale(), api: api);
    } catch (e) {
      debugPrint('Widget refresh failed: $e');
    }
  }

  /// Called with every fresh board (app open, push, button press): redraws the widget, sets the phone's
  /// own reminders for the next two days and takes away reminders of doses that are closed.
  static Future<void> afterBoardLoaded(Board board, Locale locale, {ApiClient? api}) async {
    final AppLocalizations l = lookupAppLocalizations(locale);
    final lang = locale.languageCode;

    // The next two days from the website. Failing (offline, an older website) keeps what is set already.
    List<Dose>? upcoming;
    try {
      final client = api ?? await DoseBackground.client();
      if (client != null) {
        upcoming = asList(asJson(await client.get('/doses/upcoming'))['doses'], Dose.fromJson);
      }
    } catch (e) {
      debugPrint('Upcoming doses not loaded: $e');
    }

    await WidgetUpdater.update(board, l, lang, upcoming: upcoming ?? const []);

    final items = <ReminderDose>[];
    if (upcoming != null) {
      for (final d in upcoming) {
        items.add(ReminderDose(d, d.member?.id ?? 0, d.member?.name ?? ''));
      }
    } else {
      // Today's doses from the board are still worth an alarm each.
      for (final card in board.cards) {
        for (final d in card.doses) {
          items.add(ReminderDose(d, card.member.id, card.member.name));
        }
      }
    }
    await LocalReminders.sync(items, l, lang, cancelOthers: upcoming != null);
    await DoseNotifier.clearClosed(board);
  }
}
