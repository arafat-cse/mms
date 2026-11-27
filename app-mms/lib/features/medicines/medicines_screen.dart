import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../models/models.dart';
import '../boxes/boxes_data.dart';
import '../members/members_data.dart';
import 'medicines_data.dart';

/// Medicines of one member at a time (coloured member pills on top), like the website.
class MedicinesScreen extends ConsumerStatefulWidget {
  const MedicinesScreen({super.key, this.memberId});

  final int? memberId;

  @override
  ConsumerState<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends ConsumerState<MedicinesScreen> {
  late int? _memberId = widget.memberId;

  @override
  void didUpdateWidget(MedicinesScreen old) {
    super.didUpdateWidget(old);
    // Opened again from Home / Members with another member.
    if (widget.memberId != null && widget.memberId != old.memberId) {
      _memberId = widget.memberId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(membersProvider);
    final page = ref.watch(medicinesPageProvider(_memberId));

    return Scaffold(
      appBar: AppBar(title: const Text('Medicines')),
      floatingActionButton: page.whenOrNull(
        data: (p) => p.member == null
            ? null
            : FloatingActionButton.extended(
                onPressed: () => context.push('/medicine/new?member=${p.member!.id}'),
                icon: const Icon(Icons.add),
                label: Text('Add for ${p.member!.name}'),
              ),
      ),
      body: Column(
        children: [
          members.maybeWhen(
            data: (list) => list.length < 2
                ? const SizedBox.shrink()
                : SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      children: [
                        for (final m in list)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              avatar: MemberDot(color: m.color),
                              label: Text(m.name),
                              selected: (page.value?.member?.id ?? _memberId) == m.id,
                              onSelected: (_) => setState(() => _memberId = m.id),
                            ),
                          ),
                      ],
                    ),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
          Expanded(
            child: AsyncView<MedicinesPage>(
              value: page,
              onRetry: () => ref.invalidate(medicinesPageProvider(_memberId)),
              builder: (data) => RefreshIndicator(
                onRefresh: () => ref.refresh(medicinesPageProvider(_memberId).future),
                child: _MedicinesBody(data: data),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicinesBody extends ConsumerWidget {
  const _MedicinesBody({required this.data});

  final MedicinesPage data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = data.member;
    if (member == null) {
      return ListView(children: [
        EmptyState(
          icon: Icons.person_add_alt,
          title: 'Add a member first',
          message: 'Medicines belong to a member of your family.',
          action: FilledButton(
            onPressed: () => context.push('/members/new'),
            child: const Text('Add member'),
          ),
        ),
      ]);
    }

    final active = data.medicines.where((m) => m.active).toList();
    final off = data.medicines.where((m) => !m.active).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _BoxCard(member: member),
        const SizedBox(height: 16),
        if (data.medicines.isEmpty)
          EmptyState(
            icon: Icons.medication_outlined,
            title: 'No medicines for ${member.name} yet',
            action: FilledButton(
              onPressed: () => context.push('/medicine/new?member=${member.id}'),
              child: const Text('Add medicine'),
            ),
          ),
        for (final m in active) ...[_MedicineCard(medicine: m), const SizedBox(height: 12)],
        if (off.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Switched off', style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final m in off) ...[_MedicineCard(medicine: m), const SizedBox(height: 12)],
        ],
        if (data.week.isNotEmpty) ...[
          const SizedBox(height: 8),
          SectionCard(title: 'The week at a glance', child: _WeekTable(rows: data.week)),
        ],
      ],
    );
  }
}

class _BoxCard extends ConsumerWidget {
  const _BoxCard({required this.member});

  final Member member;

  Future<void> _test(BuildContext context, WidgetRef ref, BoxBrief box) async {
    final ok = await runWithProgress(context, () async {
      await ref.read(boxesRepositoryProvider).test(box.id);
    });
    if (ok && context.mounted) {
      refreshFamilyData(ref);
      context.showMessage('Test sent. The box beeps and lights each compartment at its next check-in.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = member.box;
    if (box == null) {
      return NoticeBox(
        text: '${member.name} has no box yet. Give a box on the Members page so it can remind them.',
        tone: Tone.amber,
      );
    }
    return SectionCard(
      child: Row(
        children: [
          const Icon(Icons.inventory_2_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(box.title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                StatusChip.info(box.statusInfo),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => _test(context, ref, box),
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Test box'),
          ),
        ],
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => context.push('/medicine/${medicine.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      medicine.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: medicine.active ? null : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  SlotChip(number: medicine.slot, label: medicine.slotLabel),
                  if (medicine.isInsulin)
                    StatusChip(
                      label: 'Insulin ${Labels.insulinType(medicine.insulinType)}'.trim(),
                      tone: Tone.blue,
                    ),
                  if (!medicine.active) const StatusChip(label: 'Switched off', tone: Tone.gray),
                ],
              ),
              if (medicine.schedules.isNotEmpty) const Divider(height: 20),
              for (final s in medicine.schedules)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(
                        s.enabled ? Icons.alarm : Icons.alarm_off,
                        size: 18,
                        color: s.enabled ? AppColors.secondary : AppColors.gray,
                      ),
                      const SizedBox(width: 8),
                      Text(s.time, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          [
                            Labels.doseText(s.doseText, s.insulinUnits),
                            s.daysLabel.isEmpty ? Labels.days(s.days) : s.daysLabel,
                            if (s.meal != 'any') Labels.meal(s.meal),
                            if (!s.enabled) 'off',
                          ].where((e) => e.isNotEmpty).join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekTable extends StatelessWidget {
  const _WeekTable({required this.rows});

  final List<WeekRow> rows;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 12,
        horizontalMargin: 4,
        headingRowHeight: 36,
        dataRowMinHeight: 40,
        dataRowMaxHeight: double.infinity,
        columns: [
          const DataColumn(label: Text('Time')),
          for (final d in Labels.dayShort) DataColumn(label: Text(d)),
        ],
        rows: [
          for (final row in rows)
            DataRow(cells: [
              DataCell(Text(row.time, style: const TextStyle(fontWeight: FontWeight.bold))),
              for (final day in row.days)
                DataCell(
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final e in day)
                          Text(e.slot == null ? e.name : '${e.slot}: ${e.name}', style: small),
                      ],
                    ),
                  ),
                ),
            ]),
        ],
      ),
    );
  }
}
