import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The reminder sounds. `default` and `alarm` are the phone's own sounds; the others are in the app
/// (`android/app/src/main/res/raw`).
const reminderSoundIds = ['default', 'alarm', 'chime', 'bell', 'beep'];

/// What the family chose for the "time for medicine" reminder on THIS phone.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = true,
    this.sound = true,
    this.vibrate = true,
    this.soundId = 'default',
  });

  /// Show the reminder at all (the widget and the Taken / Missed buttons in the app stay).
  final bool enabled;

  /// Play a sound with the reminder (off = silent reminder, it still appears on the screen).
  final bool sound;
  final bool vibrate;
  final String soundId;

  ReminderSettings copyWith({bool? enabled, bool? sound, bool? vibrate, String? soundId}) => ReminderSettings(
        enabled: enabled ?? this.enabled,
        sound: sound ?? this.sound,
        vibrate: vibrate ?? this.vibrate,
        soundId: soundId ?? this.soundId,
      );

  static const _enabledKey = 'smartmms_reminder_enabled';
  static const _soundKey = 'smartmms_reminder_sound';
  static const _vibrateKey = 'smartmms_reminder_vibrate';
  static const _soundIdKey = 'smartmms_reminder_sound_id';

  /// Also used by the background code (notification buttons, push while the app is closed), so it
  /// re-reads the file: another isolate may have written it.
  static Future<ReminderSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final id = prefs.getString(_soundIdKey);
    return ReminderSettings(
      enabled: prefs.getBool(_enabledKey) ?? true,
      sound: prefs.getBool(_soundKey) ?? true,
      vibrate: prefs.getBool(_vibrateKey) ?? true,
      soundId: id != null && reminderSoundIds.contains(id) ? id : 'default',
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    await prefs.setBool(_soundKey, sound);
    await prefs.setBool(_vibrateKey, vibrate);
    await prefs.setString(_soundIdKey, soundId);
  }
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsController, ReminderSettings>(ReminderSettingsController.new);

class ReminderSettingsController extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() {
    Future.microtask(_load);
    return const ReminderSettings();
  }

  Future<void> _load() async => state = await ReminderSettings.load();

  Future<void> update(ReminderSettings Function(ReminderSettings current) change) async {
    state = change(state);
    await state.save();
  }
}
