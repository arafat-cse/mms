import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/refresh.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/file_share.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/dose_tile.dart';
import '../../models/models.dart';
import 'diabetes_data.dart';
import 'glucose_chart.dart';
import 'glucose_form.dart';

const _disclaimer =
    'SmartMMS is a reminder and logging tool. It does not calculate or recommend insulin doses and is not '
    'a medical device. Follow your doctor\'s prescription.';

/// One diabetic member: Overview | Glucose log | Insulin schedule (same tabs as the website).
class DiabetesMemberScreen extends ConsumerWidget {
  const DiabetesMemberScreen({super.key, required this.memberId});

  final int memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(diabetesOverviewProvider(memberId));
    final name = overview.value?.member.name;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(name == null ? 'Diabetes care' : 'Diabetes care · $name'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: 'Overview'), Tab(text: 'Glucose log'), Tab(text: 'Insulin')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showGlucoseForm(context, memberId: memberId),
          icon: const Icon(Icons.add),
          label: const Text('Glucose'),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(memberId: memberId),
            _GlucoseTab(memberId: memberId),
            _InsulinTab(memberId: memberId),
          ],
        ),
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer({this.text});

  final String? text;

  @override
  Widget build(BuildContext context) => NoticeBox(
        text: (text == null || text!.isEmpty) ? _disclaimer : text!,
        tone: Tone.amber,
        icon: Icons.health_and_safety_outlined,
      );
}

// ---------------------------------------------------------------- overview

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab({required this.memberId});

  final int memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(diabetesOverviewProvider(memberId));
    return AsyncView<DiabetesOverview>(
      value: overview,
      onRetry: () => ref.invalidate(diabetesOverviewProvider(memberId)),
      builder: (o) => RefreshIndicator(
        onRefresh: () => ref.refresh(diabetesOverviewProvider(memberId).future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            _Disclaimer(text: o.disclaimer),
            const SizedBox(height: 16),
            _LatestCard(member: o.member, latest: o.latest),
            const SizedBox(height: 12),
            _StatsRow(stats: o.stats, label: 'last 7 days'),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Today: insulin',
              child: o.insulinDoses.isEmpty
                  ? const Text('No insulin today.')
                  : Column(children: [for (final d in o.insulinDoses) DoseTile(dose: d)]),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Today: tablets and other',
              child: o.otherDoses.isEmpty
                  ? const Text('No other medicines today.')
                  : Column(children: [for (final d in o.otherDoses) DoseTile(dose: d)]),
            ),
            if (o.storage != null) ...[
              const SizedBox(height: 12),
              _StorageCard(storage: o.storage!),
            ],
          ],
        ),
      ),
    );
  }
}

class _LatestCard extends StatelessWidget {
  const _LatestCard({required this.member, required this.latest});

  final Member member;
  final GlucoseReading? latest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = latest;
    return SectionCard(
      title: 'Latest glucose',
      child: r == null
          ? const Text('No reading yet. Tap "+ Glucose" to add the first one.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${r.valueMgdl}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: r.level.tone.color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('mg/dL')),
                    const Spacer(),
                    StatusChip.info(r.level),
                  ],
                ),
                Text(
                  '${Labels.glucoseContext(r.context)} · ${Labels.niceDate(r.localDate)} ${r.localTime}',
                  style: theme.textTheme.bodySmall,
                ),
                if (member.glucoseLow != null && member.glucoseHigh != null)
                  Text(
                    'Target ${member.glucoseLow}–${member.glucoseHigh} mg/dL',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats, required this.label});

  final GlucoseStats stats;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: StatTile(value: Labels.number(stats.average), label: 'Average\n$label')),
            Expanded(
              child: StatTile(
                value: stats.inRangePercent == null ? '—' : '${Labels.number(stats.inRangePercent)}%',
                label: 'In range',
                tone: Tone.green,
              ),
            ),
            Expanded(child: StatTile(value: '${stats.count}', label: 'Readings')),
          ],
        ),
        Row(
          children: [
            Expanded(child: StatTile(value: '${stats.lowCount}', label: 'Low', tone: Tone.red)),
            Expanded(child: StatTile(value: '${stats.highCount}', label: 'High', tone: Tone.amber)),
            Expanded(
              child: StatTile(
                value: stats.lowest == null ? '—' : '${stats.lowest}–${stats.highest}',
                label: 'Lowest–highest',
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '"In range" = share of readings between the member\'s targets.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.storage});

  final InsulinStorage storage;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Insulin storage',
      trailing: StatusChip.info(storage.temperature),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (storage.tempC != null) InfoRow('Now', Text('${storage.tempC!.toStringAsFixed(1)} °C')),
          if (storage.tempMin != null && storage.tempMax != null)
            InfoRow('Safe range', Text('${storage.tempMin} – ${storage.tempMax} °C')),
          if (storage.box != null) InfoRow('Box', Text(storage.box!.title)),
          if (storage.help != null) ...[
            const SizedBox(height: 8),
            Text(storage.help!, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (storage.box != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/boxes/${storage.box!.id}/settings'),
                child: const Text('Box settings'),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- glucose log

class _GlucoseTab extends ConsumerStatefulWidget {
  const _GlucoseTab({required this.memberId});

  final int memberId;

  @override
  ConsumerState<_GlucoseTab> createState() => _GlucoseTabState();
}

class _GlucoseTabState extends ConsumerState<_GlucoseTab> with AutomaticKeepAliveClientMixin {
  int _days = 7;
  int _page = 1;

  GlucoseQuery get _query => (memberId: widget.memberId, days: _days, page: _page);

  @override
  bool get wantKeepAlive => true;

  Future<void> _delete(GlucoseReading r) async {
    final ok = await confirmAction(
      context,
      title: 'Delete this reading?',
      message: '${r.valueMgdl} mg/dL on ${r.localDate} ${r.localTime}.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await runWithProgress(context, () => ref.read(diabetesRepositoryProvider).deleteReading(r.id));
    if (done && mounted) refreshFamilyData(ref);
  }

  Future<void> _export() async {
    await runWithProgress(context, () async {
      final bytes = await ref.read(diabetesRepositoryProvider).exportCsv(widget.memberId, _days);
      await shareFile(bytes, 'smartmms-glucose-last-$_days-days.csv');
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final log = ref.watch(glucoseLogProvider(_query));

    return AsyncView<GlucoseLog>(
      value: log,
      onRetry: () => ref.invalidate(glucoseLogProvider(_query)),
      builder: (data) => RefreshIndicator(
        onRefresh: () => ref.refresh(glucoseLogProvider(_query).future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const _Disclaimer(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 7, label: Text('7 days')),
                      ButtonSegment(value: 14, label: Text('14 days')),
                      ButtonSegment(value: 30, label: Text('30 days')),
                    ],
                    selected: {_days},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() {
                      _days = s.first;
                      _page = 1;
                    }),
                  ),
                ),
                IconButton(tooltip: 'Download CSV', onPressed: _export, icon: const Icon(Icons.download)),
              ],
            ),
            const SizedBox(height: 12),
            _StatsRow(stats: data.stats, label: 'last $_days days'),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Glucose (mg/dL)',
              child: GlucoseChart(
                points: data.chart,
                low: data.targetLow,
                high: data.targetHigh,
                days: _days,
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Readings',
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: data.page.items.isEmpty
                  ? const Text('No readings in this period.')
                  : Column(
                      children: [
                        for (final r in data.page.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Row(
                              children: [
                                Text('${r.valueMgdl} mg/dL', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                StatusChip.info(r.level),
                              ],
                            ),
                            subtitle: Text([
                              '${r.localDate} ${r.localTime}',
                              Labels.glucoseContext(r.context),
                              if (r.note != null && r.note!.isNotEmpty) r.note!,
                              if (r.enteredBy != null) 'by ${r.enteredBy}',
                            ].join(' · ')),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'edit') showGlucoseForm(context, memberId: widget.memberId, reading: r);
                                if (v == 'delete') _delete(r);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ),
                        if (data.page.lastPage > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: data.page.hasPrevious ? () => setState(() => _page--) : null,
                                child: const Text('Previous'),
                              ),
                              Text('Page ${data.page.currentPage} of ${data.page.lastPage}'),
                              TextButton(
                                onPressed: data.page.hasNext ? () => setState(() => _page++) : null,
                                child: const Text('Next'),
                              ),
                            ],
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- insulin schedule

class _InsulinTab extends ConsumerWidget {
  const _InsulinTab({required this.memberId});

  final int memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insulin = ref.watch(insulinProvider(memberId));
    return AsyncView<List<Medicine>>(
      value: insulin,
      onRetry: () => ref.invalidate(insulinProvider(memberId)),
      builder: (list) => RefreshIndicator(
        onRefresh: () => ref.refresh(insulinProvider(memberId).future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const _Disclaimer(),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/medicine/new?member=$memberId&kind=insulin'),
              icon: const Icon(Icons.vaccines),
              label: const Text('Add insulin'),
            ),
            const SizedBox(height: 12),
            if (list.isEmpty) const EmptyState(icon: Icons.vaccines_outlined, title: 'No insulin yet'),
            for (final m in list)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              m.label,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    decoration: m.active ? null : TextDecoration.lineThrough,
                                  ),
                            ),
                          ),
                          TextButton(onPressed: () => context.push('/medicine/${m.id}'), child: const Text('Edit')),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusChip(label: Labels.insulinType(m.insulinType), tone: Tone.blue),
                          SlotChip(number: m.slot, label: m.slotLabel),
                          if (!m.active) const StatusChip(label: 'Switched off', tone: Tone.gray),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final s in m.schedules)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            [
                              s.time,
                              Labels.units(s.insulinUnits),
                              s.daysLabel.isEmpty ? Labels.days(s.days) : s.daysLabel,
                              if (s.meal != 'any') Labels.meal(s.meal),
                              if (!s.enabled) 'off',
                            ].where((e) => e.isNotEmpty).join(' · '),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
