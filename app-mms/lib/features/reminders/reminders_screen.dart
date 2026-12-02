import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/reminders/dose_notifier.dart';
import '../../core/reminders/reminder_settings.dart';
import '../../core/reminders/widget_updater.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import 'voice_section.dart';

/// More → Medicine reminders: reminder on/off, sound on/off and which sound, vibration, a test
/// reminder, and the home screen widget. These choices are for THIS phone only.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(reminderSettingsProvider);
    final controller = ref.read(reminderSettingsProvider.notifier);
    final l = context.l;
    final soundActive = settings.enabled && settings.sound;

    return Scaffold(
      appBar: AppBar(title: Text(l.reminders)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(l.reminderEnable),
            subtitle: Text(l.reminderEnableHelp),
            value: settings.enabled,
            onChanged: (v) => controller.update((s) => s.copyWith(enabled: v)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_outlined),
            title: Text(l.reminderSound),
            subtitle: Text(l.reminderSoundHelp),
            value: settings.sound,
            onChanged: settings.enabled ? (v) => controller.update((s) => s.copyWith(sound: v)) : null,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: Text(l.reminderVibrate),
            value: settings.vibrate,
            onChanged: settings.enabled ? (v) => controller.update((s) => s.copyWith(vibrate: v)) : null,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(l.reminderSoundChoose, style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final id in reminderSoundIds)
            ListTile(
              enabled: soundActive,
              leading: Icon(
                settings.soundId == id ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: settings.soundId == id && soundActive ? AppColors.primary : null,
              ),
              title: Text(DoseNotifier.soundName(l, id)),
              onTap: () async {
                // Choosing a sound plays it (a test reminder), so the family hears what they pick.
                await controller.update((s) => s.copyWith(soundId: id));
                await DoseNotifier.showTest(l);
              },
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => DoseNotifier.showTest(l),
                icon: const Icon(Icons.notifications_none),
                label: Text(l.reminderTest),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NoticeBox(text: l.reminderBoxNote, icon: Icons.sync_alt),
          ),
          const Divider(height: 32),
          const VoiceSection(),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.widgetSection, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(l.widgetHelp),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    final added = await WidgetUpdater.requestPin();
                    if (!added && context.mounted) context.showMessage(l.widgetAddManual);
                  },
                  icon: const Icon(Icons.widgets_outlined),
                  label: Text(l.widgetAdd),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
