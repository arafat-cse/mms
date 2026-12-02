import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../utils/labels.dart';
import 'dose_notifier.dart';
import 'voice_reminders.dart';
import 'reminder_settings.dart';

/// One dose that may get a reminder, with the member it belongs to.
class ReminderDose {
  const ReminderDose(this.dose, this.memberId, this.memberName);

  final Dose dose;
  final int memberId;
  final String memberName;
}

/// "Time for medicine" reminders that the phone rings by itself, at the dose time.
///
/// They need neither Firebase nor the internet at that moment: the app asks the website for the doses
/// of the next two days (`GET /doses/upcoming`) whenever it opens, a button is pressed or a push
/// arrives, and schedules one Android alarm for each time. Doses taken or missed elsewhere are
/// removed the next time the app refreshes (and at once when the website's push is set up).
class LocalReminders {
  LocalReminders._();

  /// Notification ids of the scheduled reminders: [_base] .. [_base] + [_range].
  static const _base = 4000000;
  static const _range = 900000;

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      DoseNotifier.plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Android 13+ shows no notification until the person allows it once. Asked after login.
  static Future<void> requestPermissions() async {
    try {
      await DoseNotifier.init();
      await _android?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  /// [doses] = the open doses of the next days. With [cancelOthers] false (the list is only a
  /// part of the truth, e.g. the website could not be asked) alarms already set are kept.
  static Future<void> sync(
    List<ReminderDose> doses,
    AppLocalizations l,
    String lang, {
    bool cancelOthers = true,
  }) async {
    try {
      await DoseNotifier.init();
      final plugin = DoseNotifier.plugin;
      final settings = await ReminderSettings.load();

      final pending = await plugin.pendingNotificationRequests();
      final ours = pending.where((p) => p.id >= _base && p.id < _base + _range).map((p) => p.id).toSet();

      if (!settings.enabled) {
        for (final id in ours) {
          await plugin.cancel(id: id);
        }
        return;
      }

      final voices = await VoiceReminders.loadAll();
      final exact = await _android?.canScheduleExactNotifications() ?? false;

      final now = DateTime.now().toUtc().add(const Duration(seconds: 5));
      final groups = groupByMemberAndTime(doses, now);

      final wanted = <int>{};
      for (final group in groups) {
        final first = group.doses.map((d) => d.dose.id).reduce((a, b) => a < b ? a : b);
        final id = _base + (first % _range);
        wanted.add(id);
        final ids = [for (final d in group.doses) d.dose.id]..sort();
        final slot = VoiceReminders.slotForHour(group.at.toLocal().hour);
        final channel = DoseNotifier.channelFor(settings, l, slot: slot, voice: voices[slot]);
        await _android?.createNotificationChannel(channel);

        await plugin.zonedSchedule(
          id: id,
          title: l.widgetDue,
          body: body(group, lang),
          scheduledDate: tz.TZDateTime.from(group.at, tz.UTC),
          androidScheduleMode:
              exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
          payload: jsonEncode({'route': '/home', 'ids': ids, 'member': group.memberId}),
          notificationDetails: DoseNotifier.detailsFor(channel, body(group, lang), l, ids),
        );
      }

      if (cancelOthers) {
        for (final id in ours.difference(wanted)) {
          await plugin.cancel(id: id);
        }
      }
    } catch (e) {
      debugPrint('Scheduling the reminders failed: $e');
    }
  }

  /// Doses of one member at one minute are one reminder (one notification, one Taken / Missed answer).
  /// Only doses still in the future (after [from]) count.
  @visibleForTesting
  static List<ReminderGroup> groupByMemberAndTime(List<ReminderDose> doses, DateTime from) {
    final map = <String, ReminderGroup>{};
    for (final item in doses) {
      final at = item.dose.scheduledFor?.toUtc();
      final key = item.dose.status.key;
      if (at == null || !at.isAfter(from)) continue;
      if (key != 'pending' && key != 'snoozed' && key != 'due') continue;
      final minute = DateTime.utc(at.year, at.month, at.day, at.hour, at.minute);
      final id = '${item.memberId}|${minute.millisecondsSinceEpoch}';
      map.putIfAbsent(id, () => ReminderGroup(item.memberId, item.memberName, minute, [])).doses.add(item);
    }
    final list = map.values.toList()..sort((a, b) => a.at.compareTo(b.at));
    return list;
  }

  /// "Rahima: Losartan 50 mg · 1 tablet · 8:00 AM".
  @visibleForTesting
  static String body(ReminderGroup group, String lang) {
    final time = Labels.clockText(group.doses.first.dose.localTime, lang);
    final lines = <String>[];
    for (final item in group.doses) {
      final d = item.dose;
      final units = d.insulinUnits;
      final dose = units != null
          ? '${units == units.roundToDouble() ? units.toInt() : units} ${lang == 'bn' ? 'ইউনিট' : 'units'}'
          : (d.doseText ?? '');
      final slot = d.slot == null ? '' : (lang == 'bn' ? 'খোপ ${toBanglaDigits('${d.slot}')}' : 'Box ${d.slot}');
      lines.add([d.medicine.label, dose, slot].where((p) => p.isNotEmpty).join(' · '));
    }
    return '${group.memberName} · $time\n${lines.join('\n')}';
  }

  static Future<void> cancelAll() async {
    try {
      await DoseNotifier.init();
      for (final p in await DoseNotifier.plugin.pendingNotificationRequests()) {
        if (p.id >= _base && p.id < _base + _range) await DoseNotifier.plugin.cancel(id: p.id);
      }
    } catch (e) {
      debugPrint('Cancelling the reminders failed: $e');
    }
  }
}

class ReminderGroup {
  ReminderGroup(this.memberId, this.memberName, this.at, this.doses);

  final int memberId;
  final String memberName;

  /// The dose minute, UTC.
  final DateTime at;
  final List<ReminderDose> doses;
}
