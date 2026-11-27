import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/dose_tile.dart';
import '../../models/models.dart';
import '../auth/auth_controller.dart';
import 'board_data.dart';

/// Home: today's doses of every member, alerts at the top. Reloads itself every minute.
class BoardScreen extends ConsumerStatefulWidget {
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(AppConfig.boardRefresh, (_) => _reload());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back to the app: show the latest confirmations at once.
    if (state == AppLifecycleState.resumed) _reload();
  }

  void _reload() {
    if (mounted && WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      ref.invalidate(boardProvider);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(boardProvider);
    final family = ref.watch(authProvider).family;

    return Scaffold(
      appBar: AppBar(title: Text(family?.name ?? 'SmartMMS')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/medicine/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add medicine'),
      ),
      body: AsyncView<Board>(
        value: board,
        onRetry: () => ref.invalidate(boardProvider),
        builder: (data) => RefreshIndicator(
          onRefresh: () => ref.refresh(boardProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Text(data.todayText, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _Alerts(alerts: data.alerts),
              const SizedBox(height: 16),
              if (data.cards.isEmpty)
                EmptyState(
                  icon: Icons.person_add_alt,
                  title: 'Add the first member',
                  message: 'Add the person who takes the medicines, then give them a box.',
                  action: FilledButton(
                    onPressed: () => context.push('/members/new'),
                    child: const Text('Add member'),
                  ),
                )
              else
                for (final card in data.cards) ...[
                  _MemberCard(card: card),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Alerts extends StatelessWidget {
  const _Alerts({required this.alerts});

  final List<BoardAlert> alerts;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const NoticeBox(
        text: 'No problems right now.',
        tone: Tone.green,
        icon: Icons.check_circle_outline,
      );
    }
    return Column(
      children: [
        for (final alert in alerts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: NoticeBox(
              text: alert.message,
              tone: alert.tone,
              icon: alert.tone == Tone.red ? Icons.warning_amber_rounded : Icons.info_outline,
            ),
          ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.card});

  final BoardCard card;

  @override
  Widget build(BuildContext context) {
    final member = card.member;
    final box = member.box;
    final theme = Theme.of(context);
    final progress = card.total == 0 ? 0.0 : card.taken / card.total;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MemberDot(color: member.color, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  [member.name, if (member.relation != null) '(${member.relation})'].join(' '),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (member.isDiabetic) const StatusChip(label: 'Diabetic', tone: Tone.blue),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (box == null)
                const StatusChip(label: 'No box yet', tone: Tone.gray)
              else ...[
                StatusChip.info(box.statusInfo),
                if (box.status == 'offline')
                  StatusChip(label: 'Last seen ${Labels.ago(box.lastSeenAt)}', tone: Tone.gray),
                if (box.tempAlarm) const StatusChip(label: 'Temperature alarm', tone: Tone.red),
                if (box.status != 'never' && !box.timeValid)
                  const StatusChip(label: 'Clock not set', tone: Tone.amber),
              ],
            ],
          ),
          const Divider(height: 24),
          if (card.doses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('No medicines today.', style: theme.textTheme.bodyMedium),
            )
          else ...[
            for (final dose in card.doses) DoseTile(dose: dose),
            const SizedBox(height: 8),
            Text('${card.taken}/${card.total} taken', style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: AppColors.green,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go('/medicines?member=${member.id}'),
              child: const Text('Medicines'),
            ),
          ),
        ],
      ),
    );
  }
}
