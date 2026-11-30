// Member login vs owner, against a real website with demo data (throwaway database!):
//   flutter test test/roles_contract_test.dart --dart-define=API_TEST_SERVER=http://127.0.0.1:8765
import 'package:flutter_test/flutter_test.dart';
import 'package:smartmms/core/network/api_client.dart';
import 'package:smartmms/core/network/api_exception.dart';
import 'package:smartmms/features/logins/logins_data.dart';
import 'package:smartmms/features/members/members_data.dart';
import 'package:smartmms/features/medicines/medicines_data.dart';
import 'package:smartmms/models/models.dart';

const server = String.fromEnvironment('API_TEST_SERVER');

Future<ApiClient> _login(String email, String password) async {
  final api = ApiClient()..configure(server: server);
  final json = asJson(await api.post('/auth/login', {'email': email, 'password': password, 'device_name': 'roles test'}));
  api.token = asString(json['token']);
  return api;
}

void main() {
  test('owner makes a login for one member; that login sees only that member', () async {
    final owner = await _login('owner@smartmms.test', 'password');
    final members = await MembersRepository(owner).list();
    expect(members.length, greaterThan(1));
    final mine = members.firstWhere((m) => m.name == 'Karim');
    final other = members.firstWhere((m) => m.id != mine.id);

    final created = await LoginsRepository(owner).create({
      'name': 'Karim login',
      'email': 'karim.login@example.com',
      'password': 'Karim-pass-2026',
      'member_id': mine.id,
    });
    expect(created.login.member?.id, mine.id);

    // A new login starts with a temporary password: it must choose its own first.
    final karim = await _login('karim.login@example.com', 'Karim-pass-2026');
    try {
      await karim.get('/board');
      fail('temporary password must be changed first');
    } on ApiException catch (e) {
      expect(e.code, 'must_change_password');
    }
    await karim.put('/me/password', {
      'current_password': 'Karim-pass-2026',
      'password': 'My-own-pass-2026',
      'password_confirmation': 'My-own-pass-2026',
    });

    // /me tells the app it is a member login.
    final me = asJson(await karim.get('/me'));
    final user = User.fromJson(asJson(me['user']));
    expect(user.isMemberLogin, isTrue);
    expect(user.memberId, mine.id);

    // Sees only its own member.
    final list = await MembersRepository(karim).list();
    expect(list.map((m) => m.id), [mine.id]);
    final board = Board.fromJson(asJson(await karim.get('/board')));
    expect(board.cards.map((c) => c.member.id), [mine.id]);

    // Manages its own medicines.
    final repo = MedicinesRepository(karim);
    final page = await repo.page(mine.id);
    expect(page.medicines, isNotEmpty);

    // Cannot touch another member, add members, or manage logins.
    Future<void> forbidden(Future<dynamic> Function() call) async {
      try {
        await call();
        fail('should be forbidden');
      } on ApiException catch (e) {
        expect(e.statusCode, 403);
      }
    }

    await forbidden(() => MembersRepository(karim).get(other.id));
    await forbidden(() => MedicinesRepository(karim).page(other.id));
    await forbidden(() => karim.get('/members/${other.id}/compartments'));
    await forbidden(() => MembersRepository(karim).save(null, {'name': 'Intruder', 'type': 'general'}));
    await forbidden(() => LoginsRepository(karim).list());
    await forbidden(() => karim.get('/diabetes/${other.id}'));
    await forbidden(() => karim.get('/history', query: {'member': other.id}));

    // The owner still sees everyone.
    expect((await MembersRepository(owner).list()).length, members.length);

    // The company login is refused in the app.
    final admin = ApiClient()..configure(server: server);
    try {
      await admin.post('/auth/login', {'email': 'superadmin@smartmms.test', 'password': 'password', 'device_name': 'x'});
      fail('company login must be refused');
    } on ApiException catch (e) {
      expect(e.isValidation, isTrue);
    }
  }, skip: server.isEmpty);
}
