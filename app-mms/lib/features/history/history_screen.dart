import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/file_share.dart';
import '../../core/utils/labels.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/dose_tile.dart';
import '../../models/models.dart';
import '../members/members_data.dart';
import 'history_data.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _filter = const HistoryFilter();

  static const _statuses = {
    null: 'Every status',
    'confirmed': 'Taken',
    'missed': 'Missed',
    'snoozed': 'Snoozed',
    'pending': 'Waiting',
  };

  Future<void> _pickDates(HistoryResult? current) async {
    final now = DateTime.now();
    final from = DateTime.tryParse(_filter.from ?? current?.from ?? '') ?? now.subtract(const Duration(days: 6));
    final to = DateTime.tryParse(_filter.to ?? current?.to ?? '') ?? now;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: DateTimeRange(start: from.isAfter(to) ? to : from, end: to),
    );
    if (range == null) return;
    setState(() => _filter = _filter.copyWith(
          from: () => Labels.ymd(range.start),
          to: () => Labels.ymd(range.end),
        ));
  }

  Future<void> _export() async {
    await runWithProgress(context, () async {
      final bytes = await downloadHistoryCsv(ref, _filter);
      final name = 'smartmms-history-${_filter.from ?? 'last-7-days'}_to_${_filter.to ?? Labels.ymd(DateTime.now())}.csv';
      await shareFile(bytes, name);
    });
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(membersProvider);
    final result = ref.watch(historyProvider(_filter));
    final current = result.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Download CSV',
            icon: const Icon(Icons.download),
            onPressed: _export,
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    current?.from != null
                        ? '${current!.from} → ${current.to}'
                        : (_filter.from == null ? 'Last 7 days' : '${_filter.from} → ${_filter.to}'),
                  ),
                  onPressed: () => _pickDates(current),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<int?>(
                  onSelected: (v) => setState(() => _filter = _filter.copyWith(memberId: () => v)),
                  itemBuilder: (_) => [
                    const PopupMenuItem<int?>(value: null, child: Text('Everyone')),
                    for (final m in members.value ?? const <Member>[])
                      PopupMenuItem<int?>(value: m.id, child: Text(m.name)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.person_outline, size: 18),
                    label: Text(
                      _filter.memberId == null
                          ? 'Everyone'
                          : (members.value?.where((m) => m.id == _filter.memberId).firstOrNull?.name ?? 'Member'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String?>(
                  onSelected: (v) => setState(() => _filter = _filter.copyWith(status: () => v)),
                  itemBuilder: (_) => [
                    for (final e in _statuses.entries)
                      PopupMenuItem<String?>(value: e.key, child: Text(e.value)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.filter_list, size: 18),
                    label: Text(_statuses[_filter.status] ?? 'Every status'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<HistoryResult>(
              value: result,
              onRetry: () => ref.invalidate(historyProvider(_filter)),
              builder: (data) => RefreshIndicator(
                onRefresh: () => ref.refresh(historyProvider(_filter).future),
                child: _HistoryList(
                  data: data,
                  onPage: (p) => setState(() => _filter = HistoryFilter(
                        memberId: _filter.memberId,
                        from: _filter.from,
                        to: _filter.to,
                        status: _filter.status,
                        page: p,
                      )),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.data, required this.onPage});

  final HistoryResult data;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final s = data.summary;
    final doses = data.page.items;
    final theme = Theme.of(context);

    final children = <Widget>[
      Row(
        children: [
          Expanded(child: StatTile(value: '${s.taken}', label: 'Taken', tone: Tone.green)),
          Expanded(child: StatTile(value: '${s.missed}', label: 'Missed', tone: Tone.red)),
          Expanded(child: StatTile(value: '${s.open}', label: 'Waiting / snoozed', tone: Tone.amber)),
          Expanded(
            child: StatTile(
              value: s.onTimePercent == null ? '—' : '${Labels.number(s.onTimePercent)}%',
              label: 'Taken on time (${s.total} doses)',
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ];

    if (doses.isEmpty) {
      children.add(const EmptyState(icon: Icons.history, title: 'No doses in this period'));
    } else {
      String? lastDate;
      final card = <Widget>[];
      for (final d in doses) {
        if (d.localDate != lastDate) {
          lastDate = d.localDate;
          card.add(Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(Labels.niceDate(d.localDate), style: theme.textTheme.titleSmall),
          ));
        }
        card.add(DoseTile(dose: d, showMember: true));
      }
      children.add(SectionCard(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: card),
      ));
      if (data.page.lastPage > 1) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: data.page.hasPrevious ? () => onPage(data.page.currentPage - 1) : null,
                child: const Text('Previous'),
              ),
              Text('Page ${data.page.currentPage} of ${data.page.lastPage}'),
              OutlinedButton(
                onPressed: data.page.hasNext ? () => onPage(data.page.currentPage + 1) : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ));
      }
    }

    return ListView(padding: const EdgeInsets.all(16), children: children);
  }
}
