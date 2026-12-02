import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A voice the family saved for one part of the day (stored on THIS phone only).
class VoiceClip {
  const VoiceClip({required this.uri, required this.name, required this.version});

  /// content:// address of the sound in the phone's notification sounds.
  final String uri;
  final String name;

  /// Changes every time the voice is replaced: Android fixes a channel's sound, so a new voice = a new channel.
  final int version;
}

/// "Your own voice" reminders: one voice per part of the day (morning, noon, evening, night).
class VoiceReminders {
  VoiceReminders._();

  static const slots = ['morning', 'noon', 'evening', 'night'];
  static const _channel = MethodChannel('smartmms/voice');

  /// Which part of the day a local hour belongs to. 4–11 morning, 12–15 noon, 16–19 evening, else night.
  static String slotForHour(int hour) {
    if (hour >= 4 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 16) return 'noon';
    if (hour >= 16 && hour < 20) return 'evening';
    return 'night';
  }

  static String _k(String slot, String field) => 'smartmms_voice_${slot}_$field';

  static Future<VoiceClip?> load(String slot) async {
    final p = await SharedPreferences.getInstance();
    await p.reload();
    final uri = p.getString(_k(slot, 'uri'));
    if (uri == null || uri.isEmpty) return null;
    return VoiceClip(uri: uri, name: p.getString(_k(slot, 'name')) ?? '', version: p.getInt(_k(slot, 'ver')) ?? 1);
  }

  static Future<Map<String, VoiceClip>> loadAll() async => {
        for (final s in slots)
          s: ?await load(s),
      };

  /// Android 10+ can use a saved voice as a notification sound; older phones keep the normal sound.
  static Future<bool> supported() async {
    try {
      return await _channel.invokeMethod<bool>('supported') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Saves the recording / chosen file at [path] as the voice of [slot]. Returns false when it failed.
  static Future<bool> save(String slot, String path, String name) async {
    try {
      final old = await load(slot);
      final uri = await _channel.invokeMethod<String>('install', {'path': path, 'title': 'SmartMMS $slot ${DateTime.now().millisecondsSinceEpoch}'});
      if (uri == null || uri.isEmpty) return false;
      final p = await SharedPreferences.getInstance();
      await p.setString(_k(slot, 'uri'), uri);
      await p.setString(_k(slot, 'name'), name);
      await p.setInt(_k(slot, 'ver'), (old?.version ?? 0) + 1);
      if (old != null) await _remove(old.uri);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> delete(String slot) async {
    final old = await load(slot);
    final p = await SharedPreferences.getInstance();
    await p.remove(_k(slot, 'uri'));
    await p.remove(_k(slot, 'name'));
    // The version is kept so a later voice gets a fresh channel.
    if (old != null) await _remove(old.uri);
  }

  static Future<void> _remove(String uri) async {
    try {
      await _channel.invokeMethod('remove', {'uri': uri});
    } catch (_) {}
  }
}
