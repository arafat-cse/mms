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
      appBar: AppBar(title: Text(context.l.boxes)),
      body: AsyncView<List<Box>>(
        value: boxes,
        onRetry: () => ref.invalidate(boxesProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(boxesProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (list.isEmpty)
                EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: context.l.noBoxYet,
                  message: context.l.noBoxMessage,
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
            ListTile(title: Text(context.l.giveBoxTo)),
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
      context.l.givenTo(member.name),
    );
  }

  Future<void> _takeAway(BuildContext context, WidgetRef ref) async {
    final name = box.member?.name ?? '';
    final l = context.l;
    final ok = await confirmAction(
      context,
      title: l.takeAwayTitle(name),
      message: l.takeAwayMessage(name),
      confirmLabel: l.takeAway,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await _run(context, ref, () => ref.read(boxesRepositoryProvider).unassign(box.id), l.boxFree);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = box.brief;
    final s = box.settings;
    final theme = Theme.of(context);
    final l = context.l;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined),
              const SizedBox(width: 8),
              Expanded(child: Text(b.title, style: theme.textTheme.titleMedium)),
              StatusChip.info(boxStatus(context, b)),
            ],
          ),
          const SizedBox(height: 8),
          if (box.member == null)
            StatusChip(label: l.notGiven, tone: Tone.amber)
          else
            Row(
              children: [
                MemberDot(color: box.member!.color),
                const SizedBox(width: 6),
                Text(box.member!.name),
              ],
            ),
          const Divider(height: 24),
          InfoRow(l.compartments, Text('${context.n(b.slotCount)}: ${box.slotLabels.join(', ')}')),
          InfoRow(l.lastSeenLabel, Text(Labels.ago(context, b.lastSeenAt))),
          if (box.signal != null)
            InfoRow(l.wifiSignal, Text('${box.signal}${box.rssi == null ? '' : ' (${context.n(box.rssi)} dBm)'}')),
          if (box.firmware != null) InfoRow(l.firmware, Text(box.firmware!)),
          if (b.status != 'never')
            InfoRow(
              l.clock,
              b.timeValid
                  ? Text(l.clockCorrect)
                  : StatusChip(label: l.notSet, tone: Tone.amber),
            ),
          InfoRow(
            l.temperature,
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (box.lastTempC != null) Text('${context.n(box.lastTempC!.toStringAsFixed(1))} °C'),
                StatusChip.info(box.temperature),
                if (s.tempMonitor && s.tempMin != null && s.tempMax != null)
                  Text(l.safeRange(context.n(s.tempMin), context.n(s.tempMax)), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          InfoRow(
            l.settings,
            Text(
              l.settingsSummary(
                context.n(s.snoozeMinutes),
                context.n(s.missedAfterMinutes),
                s.buzzerEnabled ? l.onWord : l.offWord,
                context.n(s.syncIntervalSec),
              ),
            ),
          ),
          if (box.testPending) ...[
            const SizedBox(height: 8),
            NoticeBox(
              text: l.testWaiting,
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
                label: Text(l.settings),
              ),
              OutlinedButton.icon(
                onPressed: () => _run(
                  context,
                  ref,
                  () => ref.read(boxesRepositoryProvider).test(box.id),
                  l.testSent,
                ),
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(l.testBox),
              ),
              if (box.member == null && box.giveTo.isNotEmpty)
                FilledButton.tonalIcon(
                  onPressed: () => _giveTo(context, ref),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(l.giveTo),
                ),
              if (box.member != null && box.canUnassign)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                  onPressed: () => _takeAway(context, ref),
                  icon: const Icon(Icons.person_remove_outlined),
                  label: Text(l.takeAwayFrom(box.member!.name)),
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
    final l = context.l;
    return Card(
      child: Column(
        children: [
          ExpansionTile(
            leading: const Icon(Icons.wifi),
            title: Text(l.guideWifi),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [Text(l.guideWifiText)],
          ),
          ExpansionTile(
            leading: const Icon(Icons.touch_app_outlined),
            title: Text(l.guideButtons),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(l.guideConfirm), Text(l.guideSnooze), Text(l.guideReset)],
          ),
          ExpansionTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(l.guideLights),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final t in [
                l.guideLight1,
                l.guideLight2,
                l.guideLight3,
                l.guideLight4,
                l.guideLight5,
                l.guideLight6,
                l.guideLight7,
              ])
                Text(t),
            ],
          ),
        ],
      ),
    );
  }
}
