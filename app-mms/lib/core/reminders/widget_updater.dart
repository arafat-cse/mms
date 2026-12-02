import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../utils/labels.dart';

/// Writes today's doses into the home screen widget's storage and asks Android to redraw it.
/// The drawing itself is `android/.../MedicineWidgetProvider.kt` (it also decides "due now" from the
/// dose time, so the card turns amber on time even when the app is closed).
class WidgetUpdater {
  WidgetUpdater._();

  /// Android class of the widget (package of the app module + class name).
  static const androidProvider = 'com.smartmms.smartmms.MedicineWidgetProvider';

  static bool get _supported => !kIsWeb && Platform.isAndroid;

  static String _digits(String text, String lang) => lang == 'bn' ? toBanglaDigits(text) : text;

  static String _doseText(AppLocalizations l, Dose dose, String lang) {
    final units = dose.insulinUnits;
    if (units != null) {
      final text = units == units.roundToDouble() ? units.toInt().toString() : units.toString();
      return l.unitsValue(_digits(text, lang));
    }
    return dose.doseText ?? '';
  }

  /// "Before meal" / "After meal" (nothing when the prescription does not say).
  static String _meal(AppLocalizations l, Dose dose) => dose.meal == 'any' ? '' : Labels.meal(l, dose.meal);

  /// [board] = what the website says right now. [l] is in the app language, [lang] is `en` or `bn`.
  static Future<void> update(Board board, AppLocalizations l, String lang, {List<Dose> upcoming = const []}) async {
    if (!_supported) return;
    try {
      final doses = <Map<String, Object?>>[];
      final seen = <int>{};
      void add(Dose dose, String memberName) {
        final at = dose.scheduledFor;
        if (at == null || !seen.add(dose.id)) return;
        final slot = dose.slot == null
            ? ''
            : ((dose.slotLabel ?? '').isEmpty
                ? l.compartmentChip(_digits('${dose.slot}', lang))
                : '${_digits('${dose.slot}', lang)} · ${dose.slotLabel}');
        doses.add({
          'id': dose.id,
          'med': dose.medicine.label,
          'detail': [memberName, _doseText(l, dose, lang), slot, _meal(l, dose)].where((p) => p.isNotEmpty).join(' · '),
          'time': Labels.clockText(dose.localTime, lang),
          'at': at.millisecondsSinceEpoch ~/ 1000,
          'st': dose.status.key,
          'ct': dose.confirmedLocalTime == null ? '' : Labels.clockText(dose.confirmedLocalTime, lang),
        });
      }

      for (final card in board.cards) {
        for (final dose in card.doses) {
          add(dose, card.member.name);
        }
      }
      // Tomorrow's doses too: the widget keeps working for two days even if the app is not opened.
      for (final dose in upcoming) {
        add(dose, dose.member?.name ?? '');
      }
      doses.sort((a, b) => (a['at']! as int).compareTo(b['at']! as int));

      await HomeWidget.saveWidgetData<String>('w_signed_in', '1');
      await HomeWidget.saveWidgetData<String>('w_lang', lang);
      await HomeWidget.saveWidgetData<String>('w_strings', jsonEncode(_strings(l)));
      await HomeWidget.saveWidgetData<String>('w_doses', jsonEncode(doses));
      await HomeWidget.updateWidget(qualifiedAndroidName: androidProvider);
    } catch (e) {
      debugPrint('Widget update failed: $e');
    }
  }

  /// Logged out: the widget asks to open the app instead of showing someone's medicines.
  static Future<void> signedOut(AppLocalizations l, String lang) async {
    if (!_supported) return;
    try {
      await HomeWidget.saveWidgetData<String>('w_signed_in', '0');
      await HomeWidget.saveWidgetData<String>('w_lang', lang);
      await HomeWidget.saveWidgetData<String>('w_strings', jsonEncode(_strings(l)));
      await HomeWidget.saveWidgetData<String>('w_doses', '[]');
      await HomeWidget.updateWidget(qualifiedAndroidName: androidProvider);
    } catch (e) {
      debugPrint('Widget update failed: $e');
    }
  }

  /// The texts the Kotlin side shows. `{n}`, `{medicine}` and `{time}` are filled in there.
  static Map<String, String> _strings(AppLocalizations l) => {
        'taken': l.doseActionTaken,
        'missed': l.doseActionMissed,
        'due': l.widgetDue,
        'next': l.widgetNext,
        'none': l.widgetNone,
        'allDone': l.widgetAllDone,
        'good': l.widgetGood,
        'someMissed': l.widgetSomeMissed('{n}'),
        'more': l.widgetMore('{n}'),
        'lastTaken': l.widgetLastTaken('{medicine}', '{time}'),
        'lastMissed': l.widgetLastMissed('{medicine}', '{time}'),
        'login': l.widgetLogin,
      };

  /// "Add to home screen" (Android 8+ launchers that allow it). False = the person must add it by hand.
  static Future<bool> requestPin() async {
    if (!_supported) return false;
    try {
      if (await HomeWidget.isRequestPinWidgetSupported() != true) return false;
      await HomeWidget.requestPinWidget(qualifiedAndroidName: androidProvider);
      return true;
    } catch (_) {
      return false;
    }
  }
}
