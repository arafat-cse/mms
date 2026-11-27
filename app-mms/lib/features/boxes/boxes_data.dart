import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../models/models.dart';

class BoxesRepository {
  BoxesRepository(this._api);

  final ApiClient _api;

  Future<List<Box>> list() async => asList(await _api.get('/boxes'), Box.fromJson);

  Future<Box> get(int id) async => Box.fromJson(asJson(await _api.get('/boxes/$id')));

  Future<List<TimezoneOption>> timezones() async =>
      asList(await _api.get('/meta/timezones'), TimezoneOption.fromJson);

  Future<Box> update(int id, Map<String, dynamic> body) async =>
      Box.fromJson(asJson(await _api.put('/boxes/$id', body)));

  Future<Box> assign(int id, int memberId) async =>
      Box.fromJson(asJson(await _api.patch('/boxes/$id/assign', {'member_id': memberId})));

  Future<Box> unassign(int id) async => Box.fromJson(asJson(await _api.patch('/boxes/$id/unassign')));

  Future<Box> test(int id) async => Box.fromJson(asJson(await _api.post('/boxes/$id/test')));
}

final boxesRepositoryProvider =
    Provider<BoxesRepository>((ref) => BoxesRepository(ref.watch(apiClientProvider)));

final boxesProvider = FutureProvider.autoDispose<List<Box>>(
  (ref) => ref.watch(boxesRepositoryProvider).list(),
);

final boxProvider = FutureProvider.autoDispose.family<Box, int>(
  (ref, id) => ref.watch(boxesRepositoryProvider).get(id),
);

/// Timezones rarely change: keep them for the whole session.
final timezonesProvider = FutureProvider<List<TimezoneOption>>(
  (ref) => ref.watch(boxesRepositoryProvider).timezones(),
);
