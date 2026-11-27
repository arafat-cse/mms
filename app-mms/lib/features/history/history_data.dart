import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../models/models.dart';

/// Filters of the history page. Null = website default (last 7 days, everyone, every status).
class HistoryFilter {
  const HistoryFilter({this.memberId, this.from, this.to, this.status, this.page = 1});

  final int? memberId;
  final String? from;
  final String? to;

  /// confirmed | missed | open | null
  final String? status;
  final int page;

  Map<String, dynamic> get query => {
        'member': memberId,
        'from': from,
        'to': to,
        'status': status,
        'page': page,
      };

  HistoryFilter copyWith({
    int? Function()? memberId,
    String? Function()? from,
    String? Function()? to,
    String? Function()? status,
    int? page,
  }) =>
      HistoryFilter(
        memberId: memberId != null ? memberId() : this.memberId,
        from: from != null ? from() : this.from,
        to: to != null ? to() : this.to,
        status: status != null ? status() : this.status,
        page: page ?? 1,
      );

  @override
  bool operator ==(Object other) =>
      other is HistoryFilter &&
      other.memberId == memberId &&
      other.from == from &&
      other.to == to &&
      other.status == status &&
      other.page == page;

  @override
  int get hashCode => Object.hash(memberId, from, to, status, page);
}

final historyProvider = FutureProvider.autoDispose.family<HistoryResult, HistoryFilter>((ref, filter) async {
  final json = await ref.watch(apiClientProvider).get('/history', query: filter.query);
  return HistoryResult.fromJson(asJson(json));
});

Future<Uint8List> downloadHistoryCsv(WidgetRef ref, HistoryFilter filter) {
  final query = filter.query..remove('page');
  return ref.read(apiClientProvider).download('/history/export', query: query);
}
