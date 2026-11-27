import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../models/models.dart';

class LoginsRepository {
  LoginsRepository(this._api);

  final ApiClient _api;

  Future<List<FamilyLogin>> list() async => asList(await _api.get('/logins'), FamilyLogin.fromJson);

  Future<TempPasswordResult> create(Map<String, dynamic> body) async =>
      TempPasswordResult.fromJson(asJson(await _api.post('/logins', body)));

  Future<FamilyLogin> toggle(int id) async =>
      FamilyLogin.fromJson(asJson(await _api.patch('/logins/$id/toggle')));

  Future<TempPasswordResult> resetPassword(int id) async =>
      TempPasswordResult.fromJson(asJson(await _api.post('/logins/$id/reset-password')));
}

final loginsRepositoryProvider =
    Provider<LoginsRepository>((ref) => LoginsRepository(ref.watch(apiClientProvider)));

final loginsProvider = FutureProvider.autoDispose<List<FamilyLogin>>(
  (ref) => ref.watch(loginsRepositoryProvider).list(),
);
