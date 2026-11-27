import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import 'boxes_data.dart';

class BoxesScreen extends ConsumerWidget {
  const BoxesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boxes = ref.watch(boxesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Boxes')),
      body: AsyncView<List<Box>>(
        value: boxes,
        onRetry: () => ref.invalidate(boxesProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(boxesProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No box yet',
                  message: 'The company gives your family its boxes. Call support if you are waiting for one.',
                ),
              for (final box in list) ...[_BoxCard(box: box), const SizedBox(height: 12)],
              const SizedBox(height: 8),
              const _Guides(),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoxCard extends ConsumerWidget {
  const _BoxCard({required this.box});

  final Box box;

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() action, String done) async {
    final ok = await runWithProgress(context, action);
    if (ok && context.mounted) {
      refreshFamilyData(ref);
      context.showMessage(done);
    }
  }

  Future<void> _giveTo(BuildContext context, WidgetRef ref) async {
    final member = await showModalBottomSheet<MemberBrief>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Give this box to')),
            for (final m in box.giveTo)
              ListTile(
                leading: MemberDot(color: m.color, size: 16),
                title: Text(m.name),
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
    );
    if (member == null || !context.mounted) return;
    await _run(
      context,
      ref,
      () => ref.read(boxesRepositoryProvider).assign(box.id, member.id),
      'The box was given to ${member.name}.',
    );
  }

  Future<void> _takeAway(BuildContext context, WidgetRef ref) async {
    final name = box.member?.name ?? '';
    final ok = await confirmAction(
      context,
      title: 'Take the box away from $name?',
      message: 'The box stops reminding $name. It stays with your family and can be given to someone else.',
      confirmLabel: 'Take away',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await _run(context, ref, () => ref.read(boxesRepositoryProvider).unassign(box.id), 'The box is free now.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = box.brief;
    final s = box.settings;
    final theme = Theme.of(context);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined),
              const SizedBox(width: 8),
              Expanded(child: Text(b.title, style: theme.textTheme.titleMedium)),
              StatusChip.info(b.statusInfo),
            ],
          ),
          const SizedBox(height: 8),
          if (box.member == null)
            const StatusChip(label: 'Not given to anyone yet', tone: Tone.amber)
          else
            Row(
              children: [
                MemberDot(color: box.member!.color),
                const SizedBox(width: 6),
                Text(box.member!.name),
              ],
            ),
          const Divider(height: 24),
          InfoRow('Compartments', Text('${b.slotCount}: ${box.slotLabels.join(', ')}')),
          InfoRow('Last seen', Text(Labels.ago(b.lastSeenAt))),
          if (box.signal != null)
            InfoRow('Wi-Fi signal', Text('${box.signal}${box.rssi == null ? '' : ' (${box.rssi} dBm)'}')),
          if (box.firmware != null) InfoRow('Firmware', Text(box.firmware!)),
          if (b.status != 'never')
            InfoRow(
              'Clock',
              b.timeValid
                  ? const Text('Correct')
                  : const StatusChip(label: 'Not set', tone: Tone.amber),
            ),
          InfoRow(
            'Temperature',
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (box.lastTempC != null) Text('${box.lastTempC!.toStringAsFixed(1)} °C'),
                StatusChip.info(box.temperature),
                if (s.tempMonitor && s.tempMin != null && s.tempMax != null)
                  Text('safe ${s.tempMin}–${s.tempMax} °C', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          InfoRow(
            'Settings',
            Text(
              'Snooze ${s.snoozeMinutes} min · missed after ${s.missedAfterMinutes} min · '
              'buzzer ${s.buzzerEnabled ? 'on' : 'off'} · check-in every ${s.syncIntervalSec} s',
            ),
          ),
          if (box.testPending) ...[
            const SizedBox(height: 8),
            const NoticeBox(
              text: 'Test is waiting for the box. It runs at the box\'s next check-in.',
              tone: Tone.amber,
              icon: Icons.hourglass_top,
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.push('/boxes/${box.id}/settings'),
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Settings'),
              ),
              OutlinedButton.icon(
                onPressed: () => _run(
                  context,
                  ref,
                  () => ref.read(boxesRepositoryProvider).test(box.id),
                  'Test sent. The box beeps and lights each compartment at its next check-in.',
                ),
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Test box'),
              ),
              if (box.member == null && box.giveTo.isNotEmpty)
                FilledButton.tonalIcon(
                  onPressed: () => _giveTo(context, ref),
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Give to…'),
                ),
              if (box.member != null && box.canUnassign)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                  onPressed: () => _takeAway(context, ref),
                  icon: const Icon(Icons.person_remove_outlined),
                  label: Text('Take away from ${box.member!.name}'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Same guides as the website's Boxes page (they match the firmware).
class _Guides extends StatelessWidget {
  const _Guides();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        children: [
          ExpansionTile(
            leading: Icon(Icons.wifi),
            title: Text('Wi-Fi'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                'We set up the Wi-Fi for you. Plug the box in at home and wait until it shows Online here '
                '(about a minute). If it stays offline, check that the home Wi-Fi works, then call support.',
              ),
            ],
          ),
          ExpansionTile(
            leading: Icon(Icons.touch_app_outlined),
            title: Text('The two buttons'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Confirm: the medicine was taken. The light goes off and the green light shows.'),
              Text('• Snooze: remind again a little later.'),
              Text('• Hold both buttons for 15 seconds: factory reset (only when support asks).'),
            ],
          ),
          ExpansionTile(
            leading: Icon(Icons.lightbulb_outline),
            title: Text('What the lights mean'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Yellow light at a compartment: take the medicine from THIS compartment now.'),
              Text('• Yellow fast blink: insulin time.'),
              Text('• Yellow slow blink: snoozed.'),
              Text('• Green: taken, thank you.'),
              Text('• Red: a dose was missed.'),
              Text('• Red double blink: the storage temperature is outside the safe range.'),
              Text('• Blue light blinking on the board: the box is offline (reminders still work).'),
            ],
          ),
        ],
      ),
    );
  }
}
