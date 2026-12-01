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

/// One diabetic member: Overview | Glucose log | Insulin schedule (same tabs as the website).
class DiabetesMemberScreen extends ConsumerWidget {
  const DiabetesMemberScreen({super.key, required this.memberId});

  final int memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(diabetesOverviewProvider(memberId));
    final name = overview.value?.member.name;
    final l = context.l;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(name == null ? l.diabetesCare : l.diabetesCareOf(name)),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: l.overview), Tab(text: l.glucoseLog), Tab(text: l.insulin)],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showGlucoseForm(context, memberId: memberId),
          icon: const Icon(Icons.add),
          label: Text(l.glucoseFab),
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
        text: (text == null || text!.isEmpty) ? context.l.disclaimer : text!,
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
            _StatsRow(stats: o.stats, label: context.l.lastNDays(context.n(7))),
            const SizedBox(height: 16),
            SectionCard(
              title: context.l.todayInsulin,
              child: o.insulinDoses.isEmpty
                  ? Text(context.l.noInsulinToday)
                  : Column(children: [for (final d in o.insulinDoses) DoseTile(dose: d)]),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: context.l.todayOther,
              child: o.otherDoses.isEmpty
                  ? Text(context.l.noOtherToday)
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
    final l = context.l;
    return SectionCard(
      title: l.latestGlucose,
      child: r == null
          ? Text(l.noReadingAddFirst)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.n(r.valueMgdl),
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
                  '${Labels.glucoseContext(l, r.context)} · ${Labels.niceDate(context, r.localDate)} ${context.n(r.localTime)}',
                  style: theme.textTheme.bodySmall,
                ),
                if (member.glucoseLow != null && member.glucoseHigh != null)
                  Text(
                    l.target(context.n(member.glucoseLow), context.n(member.glucoseHigh)),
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
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: StatTile(value: Labels.number(context, stats.average), label: '${l.average}\n$label')),
            Expanded(
              child: StatTile(
                value: stats.inRangePercent == null ? '—' : '${Labels.number(context, stats.inRangePercent)}%',
                label: l.inRange,
                tone: Tone.green,
              ),
            ),
            Expanded(child: StatTile(value: context.n(stats.count), label: l.readings)),
          ],
        ),
        Row(
          children: [
            Expanded(child: StatTile(value: context.n(stats.lowCount), label: l.low, tone: Tone.red)),
            Expanded(child: StatTile(value: context.n(stats.highCount), label: l.high, tone: Tone.amber)),
            Expanded(
              child: StatTile(
                value: stats.lowest == null ? '—' : context.n('${stats.lowest}–${stats.highest}'),
                label: l.lowestHighest,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            l.inRangeExplain,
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
      title: context.l.insulinStorage,
      trailing: StatusChip.info(storage.temperature),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (storage.tempC != null)
            InfoRow(context.l.nowLabel, Text('${context.n(storage.tempC!.toStringAsFixed(1))} °C')),
          if (storage.tempMin != null && storage.tempMax != null)
            InfoRow(context.l.safeRangeLabel, Text(context.n('${storage.tempMin} – ${storage.tempMax} °C'))),
          if (storage.box != null) InfoRow(context.l.box, Text(storage.box!.title)),
          if (storage.help != null) ...[
            const SizedBox(height: 8),
            Text(storage.help!, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (storage.box != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/boxes/${storage.box!.id}/settings'),
                child: Text(context.l.boxSettings),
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
      title: context.l.deleteReadingTitle,
      message: '${context.n('${r.valueMgdl} mg/dL')} · ${context.n(r.localDate)} ${Labels.clock(context, r.localTime)}',
      confirmLabel: context.l.delete,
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
    final l = context.l;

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
                    segments: [
                      for (final d in const [7, 14, 30])
                        ButtonSegment(value: d, label: Text(l.daysN(context.n(d)))),
                    ],
                    selected: {_days},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() {
                      _days = s.first;
                      _page = 1;
                    }),
                  ),
                ),
                IconButton(tooltip: l.downloadCsv, onPressed: _export, icon: const Icon(Icons.download)),
              ],
            ),
            const SizedBox(height: 12),
            _StatsRow(stats: data.stats, label: l.lastNDays(context.n(_days))),
            const SizedBox(height: 12),
            SectionCard(
              title: l.glucoseChartTitle,
              child: GlucoseChart(
                points: data.chart,
                low: data.targetLow,
                high: data.targetHigh,
                days: _days,
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: l.readings,
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: data.page.items.isEmpty
                  ? Text(l.noReadingsPeriod)
                  : Column(
                      children: [
                        for (final r in data.page.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Row(
                              children: [
                                Text('${context.n(r.valueMgdl)} mg/dL', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                StatusChip.info(r.level),
                              ],
                            ),
                            subtitle: Text([
                              '${Labels.shortDate(context, r.localDate)} ${Labels.clock(context, r.localTime)}',
                              Labels.glucoseContext(l, r.context),
                              if (r.note != null && r.note!.isNotEmpty) r.note!,
                              if (r.enteredBy != null) l.byName(r.enteredBy!),
                            ].join(' · ')),
                            trailing: PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'edit') showGlucoseForm(context, memberId: widget.memberId, reading: r);
                                if (v == 'delete') _delete(r);
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(value: 'edit', child: Text(l.edit)),
                                PopupMenuItem(value: 'delete', child: Text(l.delete)),
                              ],
                            ),
                          ),
                        if (data.page.lastPage > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: data.page.hasPrevious ? () => setState(() => _page--) : null,
                                child: Text(l.previous),
                              ),
                              Text(l.pageOf(context.n(data.page.currentPage), context.n(data.page.lastPage))),
                              TextButton(
                                onPressed: data.page.hasNext ? () => setState(() => _page++) : null,
                                child: Text(l.nextPage),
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
    final l = context.l;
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
              label: Text(l.addInsulin),
            ),
            const SizedBox(height: 12),
            if (list.isEmpty) EmptyState(icon: Icons.vaccines_outlined, title: l.noInsulinYet),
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
                          TextButton(onPressed: () => context.push('/medicine/${m.id}'), child: Text(l.edit)),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusChip(label: Labels.insulinType(l, m.insulinType), tone: Tone.blue),
                          SlotChip(number: m.slot, label: m.slotLabel),
                          if (!m.active) StatusChip(label: l.switchedOff, tone: Tone.gray),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final s in m.schedules)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            [
                              Labels.clock(context, s.time),
                              Labels.units(context, s.insulinUnits),
                              s.daysLabel.isEmpty ? Labels.days(context, s.days) : s.daysLabel,
                              if (s.meal != 'any') Labels.meal(l, s.meal),
                              if (!s.enabled) l.offWord,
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
