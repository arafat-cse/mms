import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import '../../models/models.dart';

class MembersRepository {
  MembersRepository(this._api);

  final ApiClient _api;

  Future<List<Member>> list() async => asList(await _api.get('/members'), Member.fromJson);

  Future<Member> get(int id) async => Member.fromJson(asJson(await _api.get('/members/$id')));

  Future<MemberFormOptions> formOptions(int? memberId) async => MemberFormOptions.fromJson(
        asJson(await _api.get('/members/form-options', query: {'member': memberId})),
      );

  Future<List<Compartment>> compartments(int memberId) async =>
      asList(await _api.get('/members/$memberId/compartments'), Compartment.fromJson);

  /// Saves the member. When a login was created with it, `newLogin` has the one-time password.
  Future<({Member member, TempPasswordResult? newLogin})> saveWithLogin(int? id, Map<String, dynamic> body) async {
    final json = asJson(id == null ? await _api.post('/members', body) : await _api.put('/members/$id', body));
    return (
      member: Member.fromJson(json),
      newLogin: json['new_login'] is Map ? TempPasswordResult.fromJson(asJson(json['new_login'])) : null,
    );
  }

  Future<Member> save(int? id, Map<String, dynamic> body) async => (await saveWithLogin(id, body)).member;

  Future<void> delete(int id) => _api.delete('/members/$id');
}

final membersRepositoryProvider =
    Provider<MembersRepository>((ref) => MembersRepository(ref.watch(apiClientProvider)));

final membersProvider = FutureProvider.autoDispose<List<Member>>(
  (ref) => ref.watch(membersRepositoryProvider).list(),
);

final memberProvider = FutureProvider.autoDispose.family<Member, int>(
  (ref, id) => ref.watch(membersRepositoryProvider).get(id),
);

final memberFormOptionsProvider = FutureProvider.autoDispose.family<MemberFormOptions, int?>(
  (ref, memberId) => ref.watch(membersRepositoryProvider).formOptions(memberId),
);

final compartmentsProvider = FutureProvider.autoDispose.family<List<Compartment>, int>(
  (ref, memberId) => ref.watch(membersRepositoryProvider).compartments(memberId),
);
