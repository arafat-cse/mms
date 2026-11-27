import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../models/models.dart';

class DiabetesRepository {
  DiabetesRepository(this._api);

  final ApiClient _api;

  Future<List<DiabeticSummary>> list() async =>
      asList(await _api.get('/diabetes'), DiabeticSummary.fromJson);

  Future<DiabetesOverview> overview(int memberId) async =>
      DiabetesOverview.fromJson(asJson(await _api.get('/diabetes/$memberId')));

  Future<GlucoseLog> glucose(int memberId, int days, int page) async => GlucoseLog.fromJson(
        asJson(await _api.get('/diabetes/$memberId/glucose', query: {'days': days, 'page': page})),
      );

  Future<List<Medicine>> insulin(int memberId) async =>
      asList(await _api.get('/diabetes/$memberId/insulin'), Medicine.fromJson);

  Future<GlucoseSaveResult> saveReading({
    required int memberId,
    int? readingId,
    required Map<String, dynamic> body,
  }) async {
    final json = readingId == null
        ? await _api.post('/diabetes/$memberId/glucose', body)
        : await _api.put('/glucose/$readingId', body);
    return GlucoseSaveResult.fromJson(asJson(json));
  }

  Future<void> deleteReading(int id) => _api.delete('/glucose/$id');

  Future<Uint8List> exportCsv(int memberId, int days) =>
      _api.download('/diabetes/$memberId/glucose/export', query: {'days': days});
}

final diabetesRepositoryProvider =
    Provider<DiabetesRepository>((ref) => DiabetesRepository(ref.watch(apiClientProvider)));

final diabeticMembersProvider = FutureProvider.autoDispose<List<DiabeticSummary>>(
  (ref) => ref.watch(diabetesRepositoryProvider).list(),
);

final diabetesOverviewProvider = FutureProvider.autoDispose.family<DiabetesOverview, int>(
  (ref, memberId) => ref.watch(diabetesRepositoryProvider).overview(memberId),
);

typedef GlucoseQuery = ({int memberId, int days, int page});

final glucoseLogProvider = FutureProvider.autoDispose.family<GlucoseLog, GlucoseQuery>(
  (ref, q) => ref.watch(diabetesRepositoryProvider).glucose(q.memberId, q.days, q.page),
);

final insulinProvider = FutureProvider.autoDispose.family<List<Medicine>, int>(
  (ref, memberId) => ref.watch(diabetesRepositoryProvider).insulin(memberId),
);
