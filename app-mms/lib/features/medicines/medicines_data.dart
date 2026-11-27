import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../models/models.dart';

class MedicinesRepository {
  MedicinesRepository(this._api);

  final ApiClient _api;

  Future<MedicinesPage> page(int? memberId) async =>
      MedicinesPage.fromJson(asJson(await _api.get('/medicines', query: {'member': memberId})));

  Future<Medicine> get(int id) async => Medicine.fromJson(asJson(await _api.get('/medicines/$id')));

  /// The add-medicine wizard in one call. Returns the saved medicine and the summary sentence.
  Future<({Medicine medicine, String summary})> create(Map<String, dynamic> body) async {
    final json = asJson(await _api.post('/medicines', body));
    return (
      medicine: Medicine.fromJson(asJson(json['medicine'])),
      summary: asStringOr(json['summary'], 'Medicine saved.'),
    );
  }

  Future<Medicine> update(int id, Map<String, dynamic> body) async =>
      Medicine.fromJson(asJson(await _api.put('/medicines/$id', body)));

  Future<Medicine> toggle(int id) async =>
      Medicine.fromJson(asJson(await _api.patch('/medicines/$id/toggle')));

  Future<void> delete(int id) => _api.delete('/medicines/$id');

  Future<List<Schedule>> addTimes(int medicineId, Map<String, dynamic> body) async =>
      asList(await _api.post('/medicines/$medicineId/times', body), Schedule.fromJson);

  Future<Schedule> updateTime(int id, Map<String, dynamic> body) async =>
      Schedule.fromJson(asJson(await _api.put('/times/$id', body)));

  Future<Schedule> toggleTime(int id) async =>
      Schedule.fromJson(asJson(await _api.patch('/times/$id/toggle')));

  Future<void> deleteTime(int id) => _api.delete('/times/$id');
}

final medicinesRepositoryProvider =
    Provider<MedicinesRepository>((ref) => MedicinesRepository(ref.watch(apiClientProvider)));

/// Medicines page of one member (null = the first member).
final medicinesPageProvider = FutureProvider.autoDispose.family<MedicinesPage, int?>(
  (ref, memberId) => ref.watch(medicinesRepositoryProvider).page(memberId),
);

final medicineProvider = FutureProvider.autoDispose.family<Medicine, int>(
  (ref, id) => ref.watch(medicinesRepositoryProvider).get(id),
);
