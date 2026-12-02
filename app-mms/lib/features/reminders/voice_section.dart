import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../../core/reminders/dose_notifier.dart';
import '../../core/reminders/voice_reminders.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';

/// "Your own voice": one voice per part of the day, recorded here or picked from a file
/// (for example a voice note the mother sent on WhatsApp). Stored on this phone only.
class VoiceSection extends StatefulWidget {
  const VoiceSection({super.key});

  @override
  State<VoiceSection> createState() => _VoiceSectionState();
}

class _VoiceSectionState extends State<VoiceSection> {
  static const _maxSeconds = 30;

  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  Timer? _limit;

  Map<String, VoiceClip> _clips = {};
  bool _supported = true;
  String? _recording; // slot being recorded
  String? _playing; // slot being played

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = null);
    });
    _reload();
  }

  @override
  void dispose() {
    _limit?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final clips = await VoiceReminders.loadAll();
    final supported = await VoiceReminders.supported();
    if (mounted) {
      setState(() {
        _clips = clips;
        _supported = supported;
      });
    }
  }

  String _slotName(AppLocalizations l, String slot) => switch (slot) {
        'morning' => l.voiceMorning,
        'noon' => l.voiceNoon,
        'evening' => l.voiceEvening,
        _ => l.voiceNight,
      };

  Future<void> _record(String slot) async {
    final l = context.l;
    await _player.stop();
    if (!await _recorder.hasPermission()) {
      if (mounted) context.showMessage(l.voiceNeedMic);
      return;
    }
    final path = '${Directory.systemTemp.path}/voice_${slot}_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, numChannels: 1), path: path);
    setState(() {
      _recording = slot;
      _playing = null;
    });
    _limit = Timer(const Duration(seconds: _maxSeconds), () => _stopRecording(slot));
  }

  Future<void> _stopRecording(String slot) async {
    _limit?.cancel();
    final l = context.l;
    final path = await _recorder.stop();
    if (mounted) setState(() => _recording = null);
    if (path == null) return;
    await _store(slot, path, l.voiceRecordedName);
  }

  Future<void> _pick(String slot) async {
    final l = context.l;
    final file = await FilePicker.pickFile(type: FileType.audio);
    final path = file?.path;
    if (path == null) return;
    await _store(slot, path, file!.name.isEmpty ? l.voiceFileName : file.name);
  }

  Future<void> _store(String slot, String path, String name) async {
    final l = context.l;
    final ok = await VoiceReminders.save(slot, path, name);
    try {
      File(path).deleteSync();
    } catch (_) {}
    await _reload();
    if (mounted) context.showMessage(ok ? l.voiceSaved : l.voiceFailed);
  }

  Future<void> _togglePlay(String slot) async {
    if (_playing == slot) {
      await _player.stop();
      setState(() => _playing = null);
      return;
    }
    final clip = _clips[slot];
    if (clip == null) return;
    await _player.stop();
    setState(() => _playing = slot);
    try {
      await _player.play(UrlSource(clip.uri));
    } catch (_) {
      if (mounted) setState(() => _playing = null);
    }
  }

  Future<void> _delete(String slot) async {
    await VoiceReminders.delete(slot);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.voiceSection, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(l.voiceHelp),
          if (!_supported) ...[
            const SizedBox(height: 8),
            NoticeBox(text: l.voiceOldPhone, icon: Icons.info_outline),
          ],
          const SizedBox(height: 8),
          for (final slot in VoiceReminders.slots) _slotCard(context, l, slot),
        ],
      ),
    );
  }

  Widget _slotCard(BuildContext context, AppLocalizations l, String slot) {
    final clip = _clips[slot];
    final recording = _recording == slot;
    final busy = _recording != null && !recording;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_slotName(l, slot), style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              recording ? l.voiceRecording : (clip == null ? l.voiceNone : clip.name),
              style: TextStyle(color: recording ? AppColors.red : null),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (recording)
                  FilledButton.icon(
                    onPressed: () => _stopRecording(slot),
                    icon: const Icon(Icons.stop),
                    label: Text(l.voiceStop),
                  )
                else ...[
                  FilledButton.icon(
                    onPressed: busy ? null : () => _record(slot),
                    icon: const Icon(Icons.mic),
                    label: Text(l.voiceRecord),
                  ),
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _pick(slot),
                    icon: const Icon(Icons.audio_file_outlined),
                    label: Text(l.voicePick),
                  ),
                  if (clip != null) ...[
                    OutlinedButton.icon(
                      onPressed: busy ? null : () => _togglePlay(slot),
                      icon: Icon(_playing == slot ? Icons.stop_circle_outlined : Icons.play_arrow),
                      label: Text(_playing == slot ? l.voiceStopPlay : l.voicePlay),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy ? null : () => DoseNotifier.showTest(l, slot: slot),
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: Text(l.voiceTest),
                    ),
                    TextButton.icon(
                      onPressed: busy ? null : () => _delete(slot),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.voiceDelete),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
