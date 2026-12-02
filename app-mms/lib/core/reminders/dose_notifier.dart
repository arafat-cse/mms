import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import 'dose_background.dart';
import 'reminder_settings.dart';
import 'voice_reminders.dart';

/// Shows the "time for medicine" reminder (with Taken / Missed buttons) on this phone.
///
/// The website sends a data-only push when a dose is due; this class turns it into a notification
/// with the sound the family chose here. It works in any isolate (app open, closed, notification
/// button), so it has no Riverpod and no BuildContext.
class DoseNotifier {
  DoseNotifier._();

  static final plugin = FlutterLocalNotificationsPlugin();

  /// The website's alerts (missed dose, temperature, box offline) use this channel.
  static const alertChannelId = 'smartmms_alerts';

  static const _takenAction = 'taken';
  static const _missedAction = 'missed';

  static bool _ready = false;
  static void Function(String route)? _onOpen;

  // One notification per member (a new reminder for the member replaces the old one).
  static int _notificationId(int memberId) => 1000000 + memberId;
  static const _failureId = 2000000;
  static const _testId = 3000000;

  /// [onOpen] gets the page to open when a notification is tapped (app isolate only).
  static Future<void> init({void Function(String route)? onOpen}) async {
    if (onOpen != null) _onOpen = onOpen;
    if (_ready) return;
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: doseNotificationBackground,
    );
    _ready = true;
  }

  // ------------------------------------------------------------------ channels

  /// One channel per sound and vibration choice: Android fixes a channel's sound when it is created,
  /// so a changed choice needs another channel.
  static AndroidNotificationChannel channelFor(ReminderSettings s, AppLocalizations l, {String? slot, VoiceClip? voice}) {
    final vib = s.vibrate;
    final tail = vib ? 'v' : 'q';
    final name = l.doseChannelName;
    final desc = l.doseChannelDesc;

    if (!s.sound) {
      return AndroidNotificationChannel(
        'smartmms_dose_silent_$tail',
        '$name – ${l.reminderSound}: ✕',
        description: desc,
        importance: Importance.high,
        playSound: false,
        enableVibration: vib,
      );
    }

    // The family's own voice for this part of the day replaces the sound (played like an alarm).
    if (voice != null && slot != null) {
      return AndroidNotificationChannel(
        'smartmms_dose_voice_${slot}_${voice.version}_$tail',
        '$name – ${l.voiceChannelName}',
        description: desc,
        importance: Importance.max,
        sound: UriAndroidNotificationSound(voice.uri),
        enableVibration: vib,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );
    }

    final AndroidNotificationSound? sound = switch (s.soundId) {
      'alarm' => const UriAndroidNotificationSound('content://settings/system/alarm_alert'),
      'chime' => const RawResourceAndroidNotificationSound('chime'),
      'bell' => const RawResourceAndroidNotificationSound('bell'),
      'beep' => const RawResourceAndroidNotificationSound('beep'),
      _ => null,
    };
    return AndroidNotificationChannel(
      'smartmms_dose_${s.soundId}_$tail',
      '$name – ${soundName(l, s.soundId)}',
      description: desc,
      importance: Importance.max,
      sound: sound,
      enableVibration: vib,
      audioAttributesUsage: s.soundId == 'alarm' ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
    );
  }

  static String soundName(AppLocalizations l, String id) => switch (id) {
        'alarm' => l.soundAlarm,
        'chime' => l.soundChime,
        'bell' => l.soundBell,
        'beep' => l.soundBeep,
        _ => l.soundDefault,
      };

  // ------------------------------------------------------------------ showing

  /// A "due" push (data: type, member_id, dose_ids, title, body). Does nothing when the family
  /// switched reminders off on this phone.
  static Future<void> showDue(Map<String, dynamic> data) async {
    final settings = await ReminderSettings.load();
    if (!settings.enabled) return;

    final ids = _ids(data['dose_ids']);
    if (ids.isEmpty) return;
    final slot = VoiceReminders.slotForHour(DateTime.now().hour);
    final memberId = int.tryParse('${data['member_id']}') ?? 0;
    final l = lookupAppLocalizations(await DoseBackground.savedLocale());

    await _show(
      id: _notificationId(memberId),
      title: '${data['title'] ?? l.widgetDue}',
      body: '${data['body'] ?? ''}',
      settings: settings,
      l: l,
      doseIds: ids,
      memberId: memberId,
      slot: slot,
    );
  }

  /// "Send a test reminder": looks and sounds like the real one, without buttons.
  static Future<void> showTest(AppLocalizations l, {String? slot}) async {
    await init();
    // Android 13+: the person must allow notifications once (Firebase asks too when it is set up).
    await plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _show(
      id: _testId,
      title: l.reminderTestTitle,
      body: l.reminderTestBody,
      settings: await ReminderSettings.load(),
      l: l,
      doseIds: const [],
      memberId: 0,
      testing: true,
      slot: slot,
    );
  }

  static Future<void> _show({
    required int id,
    required String title,
    required String body,
    required ReminderSettings settings,
    required AppLocalizations l,
    required List<int> doseIds,
    required int memberId,
    bool testing = false,
    String? slot,
  }) async {
    await init();
    final voice = slot == null ? null : await VoiceReminders.load(slot);
    final channel = channelFor(settings, l, slot: slot, voice: voice);
    await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);

    await plugin.show(
      id: id,
      title: title,
      body: body,
      payload: jsonEncode({'route': '/home', 'ids': doseIds, 'member': memberId}),
      notificationDetails: detailsFor(channel, body, l, doseIds, testing: testing),
    );
  }

  /// How a reminder looks and sounds (shown now by [showDue] or scheduled by LocalReminders).
  static NotificationDetails detailsFor(
    AndroidNotificationChannel channel,
    String body,
    AppLocalizations l,
    List<int> doseIds, {
    bool testing = false,
  }) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: channel.importance,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          playSound: channel.playSound,
          sound: channel.sound,
          enableVibration: channel.enableVibration,
          audioAttributesUsage: channel.audioAttributesUsage,
          styleInformation: BigTextStyleInformation(body),
          // Stays until the family answers (or the dose is closed on the box / another phone).
          autoCancel: false,
          timeoutAfter: testing ? 15000 : null,
          actions: doseIds.isEmpty
              ? null
              : [
                  AndroidNotificationAction(_takenAction, l.doseActionTaken, cancelNotification: true),
                  AndroidNotificationAction(_missedAction, l.doseActionMissed, cancelNotification: true),
                ],
        ),
      );

  /// "Could not save" for a notification button pressed while offline.
  static Future<void> _showFailure() async {
    await init();
    final l = lookupAppLocalizations(await DoseBackground.savedLocale());
    await plugin.show(
      id: _failureId,
      title: l.appName,
      body: l.doseActionFailed,
      payload: jsonEncode({'route': '/home'}),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          alertChannelId,
          l.notificationChannelName,
          importance: Importance.high,
          priority: Priority.high,
          timeoutAfter: 60000,
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ clearing

  /// Takes the reminder away for members who have no dose waiting any more (taken or missed on the
  /// box, on another phone, on the website, or by the server).
  static Future<void> clearClosed(Board board) async {
    await init();
    for (final card in board.cards) {
      final waiting = card.doses.any((d) => d.status.key == 'due' || d.status.key == 'snoozed');
      if (!waiting) await plugin.cancel(id: _notificationId(card.member.id));
    }
  }

  static Future<void> cancelAll() async {
    await init();
    await plugin.cancelAll();
  }

  // ------------------------------------------------------------------ taps and buttons

  static Future<void> _onResponse(NotificationResponse response) => handleResponse(response);

  /// Runs in the app isolate (tap, button while the app is open) and in a background isolate (button
  /// while the app is closed).
  static Future<void> handleResponse(NotificationResponse response) async {
    Map<String, dynamic> payload = const {};
    try {
      final decoded = jsonDecode(response.payload ?? '');
      if (decoded is Map<String, dynamic>) payload = decoded;
    } catch (_) {
      // An older alert: the payload is just the page to open.
    }

    final action = response.actionId;
    if (action == _takenAction || action == _missedAction) {
      final ids = _ids(payload['ids']);
      final memberId = payload['member'] is int ? payload['member'] as int : 0;
      final saved = await DoseBackground.apply(ids, taken: action == _takenAction);
      if (saved) {
        // The reminder that was answered goes away (a pushed one and a phone-scheduled one).
        await plugin.cancel(id: _notificationId(memberId));
        if (response.id != null) await plugin.cancel(id: response.id!);
      } else {
        await _showFailure();
      }
      return;
    }

    final route = payload['route'] is String ? payload['route'] as String : (response.payload ?? '');
    if (route.startsWith('/')) _onOpen?.call(route);
  }

  static List<int> _ids(Object? raw) {
    if (raw is List) return raw.map((e) => int.tryParse('$e')).whereType<int>().toList();
    return '$raw'.split(',').map((e) => int.tryParse(e.trim())).whereType<int>().toList();
  }
}

/// Notification button pressed while the app is closed (separate isolate).
@pragma('vm:entry-point')
void doseNotificationBackground(NotificationResponse response) {
  unawaited(DoseNotifier.handleResponse(response));
}
