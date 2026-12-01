// Runs the app's repositories and models against a real SmartMMS website with demo data.
// Skipped unless API_TEST_SERVER is set, e.g.:
//   flutter test test/api_contract_test.dart --dart-define=API_TEST_SERVER=http://127.0.0.1:8765
// The website must be seeded with the demo data (php artisan migrate:fresh --seed) on a THROWAWAY database:
// this test adds a member, a medicine, a glucose reading and a login.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartmms/core/network/api_client.dart';
import 'package:smartmms/core/network/api_exception.dart';
import 'package:smartmms/features/boxes/boxes_data.dart';
import 'package:smartmms/features/diabetes/diabetes_data.dart';
import 'package:smartmms/features/logins/logins_data.dart';
import 'package:smartmms/features/medicines/medicines_data.dart';
import 'package:smartmms/features/members/members_data.dart';
import 'package:smartmms/features/prescription/prescription_data.dart';
import 'package:smartmms/models/models.dart';

const server = String.fromEnvironment('API_TEST_SERVER');

void main() {
  final api = ApiClient();

  setUpAll(() async {
    if (server.isEmpty) return;
    api.configure(server: server);
    final json = asJson(await api.post('/auth/login', {
      'email': 'owner@smartmms.test',
      'password': 'password',
      'device_name': 'contract test',
    }));
    api.token = asString(json['token']);
    expect(User.fromJson(asJson(json['user'])).isOwner, isTrue);
  });

  test('wrong password gives the neutral field error', () async {
    final client = ApiClient()..configure(server: server);
    try {
      await client.post('/auth/login', {'email': 'owner@smartmms.test', 'password': 'nope', 'device_name': 'x'});
      fail('should not log in');
    } on ApiException catch (e) {
      expect(e.statusCode, 422);
      expect(e.field('email'), isNotNull);
    }
  }, skip: server.isEmpty);

  test('me + board', () async {
    final me = asJson(await api.get('/me'));
    expect(Family.fromJson(asJson(me['family'])).name, isNotEmpty);
    final board = Board.fromJson(asJson(await api.get('/board')));
    expect(board.cards, isNotEmpty);
    expect(board.todayText, isNotEmpty);
    for (final card in board.cards) {
      for (final d in card.doses) {
        expect(d.localTime, matches(RegExp(r'^\d\d:\d\d$')));
        expect(d.status.key, isNotEmpty);
      }
    }
  }, skip: server.isEmpty);

  test('dose actions: taken / missed from the phone, like the box buttons', () async {
    final board = Board.fromJson(asJson(await api.get('/board')));
    final doses = [for (final card in board.cards) ...card.doses];
    // A dose that is open (waiting for "taken") and already due or within the hour.
    final open = doses.where((d) => d.status.key == 'due' || d.status.key == 'snoozed').toList();
    if (open.isEmpty) return; // demo data has no open dose right now: nothing to press
    final taken = Dose.fromJson(asJson(await api.post('/doses/${open.first.id}/confirm')));
    expect(taken.status.key, 'confirmed');
    // Pressing it again is harmless; a taken dose can never become "missed".
    expect(Dose.fromJson(asJson(await api.post('/doses/${open.first.id}/confirm'))).status.key, 'confirmed');
    try {
      await api.post('/doses/${open.first.id}/miss');
      fail('a taken dose must not become missed');
    } on ApiException catch (e) {
      expect(e.statusCode, 422);
    }
  }, skip: server.isEmpty);

  test('members, compartments, medicines, week', () async {
    final members = await MembersRepository(api).list();
    expect(members, isNotEmpty);
    final withBox = members.firstWhere((m) => m.box != null);
    final options = await MembersRepository(api).formOptions(withBox.id);
    expect(options.colors, isNotEmpty);
    final compartments = await MembersRepository(api).compartments(withBox.id);
    expect(compartments.length, withBox.box!.slotCount);
    final page = await MedicinesRepository(api).page(withBox.id);
    expect(page.member!.id, withBox.id);
    expect(page.medicines, isNotEmpty);
    expect(page.week.every((r) => r.days.length == 7), isTrue);
    final one = await MedicinesRepository(api).get(page.medicines.first.id);
    expect(one.schedules, isNotEmpty);
  }, skip: server.isEmpty);

  test('add member, add medicine with the wizard, edit, delete', () async {
    final members = MembersRepository(api);
    final options = await members.formOptions(null);
    final member = await members.save(null, {
      'name': 'Contract Test',
      'relation': 'other',
      'age': 70,
      'color': options.colors.first,
      'type': 'general',
      'device_id': options.freeBoxes.isEmpty ? null : options.freeBoxes.first.id,
    });
    expect(member.name, 'Contract Test');

    final meds = MedicinesRepository(api);
    final created = await meds.create({
      'member_id': member.id,
      'name': 'Testamol',
      'strength': '10 mg',
      'kind': 'oral',
      'slot': member.box == null ? null : 1,
      'times': ['08:00', '20:00'],
      'days': [0, 1, 2, 3, 4, 5, 6],
      'dose_text': '1 tablet',
      'meal': 'after_meal',
    });
    expect(created.medicine.schedules.length, 2);
    expect(created.summary, contains('08:00'));

    final updated = await meds.update(created.medicine.id, {'name': 'Testamol Plus', 'slot': created.medicine.slot});
    expect(updated.name, 'Testamol Plus');
    final off = await meds.toggleTime(created.medicine.schedules.first.id);
    expect(off.enabled, isFalse);
    final added = await meds.addTimes(created.medicine.id, {'times': ['13:00'], 'days': [1, 3], 'dose_text': 'half'});
    expect(added.single.time, '13:00');

    // A validation error comes back with field names the forms can show.
    try {
      await meds.create({'member_id': member.id, 'name': '', 'kind': 'oral', 'times': [], 'days': []});
      fail('should be refused');
    } on ApiException catch (e) {
      expect(e.isValidation, isTrue);
      expect(e.hasAny(['name', 'times', 'days']), isTrue);
    }

    await meds.delete(created.medicine.id);
    await members.delete(member.id);
  }, skip: server.isEmpty);

  test('boxes, timezones, history', () async {
    final boxes = await BoxesRepository(api).list();
    expect(boxes, isNotEmpty);
    expect(boxes.first.slotLabels.length, boxes.first.brief.slotCount);
    expect(await BoxesRepository(api).timezones(), isNotEmpty);
    final tested = await BoxesRepository(api).test(boxes.first.id);
    expect(tested.testPending, isTrue);

    final history = HistoryResult.fromJson(asJson(await api.get('/history')));
    expect(history.summary.total, greaterThanOrEqualTo(0));
    expect(history.from, isNotNull);
    final csv = await api.download('/history/export');
    expect(csv.length, greaterThan(10));
  }, skip: server.isEmpty);

  test('diabetes overview, glucose log, add reading, insulin', () async {
    final repo = DiabetesRepository(api);
    final list = await repo.list();
    expect(list, isNotEmpty);
    final id = list.first.member.id;
    final overview = await repo.overview(id);
    expect(overview.disclaimer, isNotEmpty);
    final now = DateTime.now().subtract(const Duration(hours: 1));
    final saved = await repo.saveReading(memberId: id, body: {
      'value_mgdl': 450,
      'context': 'random',
      'measured_at': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
          '${now.hour.toString().padLeft(2, '0')}:00',
    });
    expect(saved.reading.valueMgdl, 450);
    expect(saved.safetyNote, isNotNull, reason: '450 mg/dL is far outside the usual range');
    final log = await repo.glucose(id, 7, 1);
    expect(log.chart, isNotEmpty);
    expect(log.page.items.any((r) => r.id == saved.reading.id), isTrue);
    await repo.deleteReading(saved.reading.id);
    expect(await repo.insulin(id), isNotEmpty);
  }, skip: server.isEmpty);

  test('family logins: create, switch off, new password', () async {
    final repo = LoginsRepository(api);
    final created = await repo.create({'name': 'Contract Relative', 'email': 'contract.relative@example.com'});
    expect(created.temporaryPassword, isNotEmpty);
    final off = await repo.toggle(created.login.id);
    expect(off.active, isFalse);
    final reset = await repo.resetPassword(created.login.id);
    expect(reset.login.mustChangePassword, isTrue);
    expect((await repo.list()).any((l) => l.isOwner), isTrue);
  }, skip: server.isEmpty);

  test('Bangla: website texts come in Bangla, codes stay the same', () async {
    api.language = 'bn';
    try {
      final board = Board.fromJson(asJson(await api.get('/board')));
      final bangla = RegExp('[\u0980-\u09FF]');
      expect(board.todayText, matches(bangla));
      final doses = board.cards.expand((c) => c.doses).toList();
      expect(doses, isNotEmpty);
      expect(doses.first.status.label, matches(bangla));
      expect(doses.first.localTime, matches(RegExp(r'^\d\d:\d\d$')), reason: 'data stays ASCII');
      expect(['confirmed', 'missed', 'snoozed', 'due', 'pending'], contains(doses.first.status.key));
      try {
        await MedicinesRepository(api).create({'name': '', 'kind': 'oral', 'times': [], 'days': []});
        fail('should be refused');
      } on ApiException catch (e) {
        expect(e.message, matches(bangla));
      }
    } finally {
      api.language = 'en';
    }
  }, skip: server.isEmpty);

  test('push token: register, update language, remove', () async {
    await api.post('/push-tokens', {'token': 'contract-test-token', 'platform': 'android', 'locale': 'bn'});
    await api.post('/push-tokens', {'token': 'contract-test-token', 'platform': 'android', 'locale': 'en'});
    await api.delete('/push-tokens', {'token': 'contract-test-token'});
    await api.delete('/push-tokens', {'token': 'never-registered'});
  }, skip: server.isEmpty);

  test('prescription scan (server with PRESCRIPTION_SCAN_DRIVER=fake): read, then add per compartment', () async {
    // A tiny JPEG (the server checks the file really is an image).
    final jpeg = base64Decode(
      '/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA=',
    );
    final members = await MembersRepository(api).list();
    final member = members.firstWhere((m) => m.box != null);

    final result = await PrescriptionRepository(api).scan(member.id, jpeg);
    if (result.manual) {
      markTestSkipped('Server scan is not in fake mode: ${result.problemCode}');
      return;
    }
    expect(result.medicines.map((m) => m.name), containsAll(['Napa', 'Mixtard 30']));
    expect(result.suggestedSlots['morning'], 1);
    expect(result.warnings, isNotEmpty);

    final napa = result.medicines.firstWhere((m) => m.name == 'Napa');
    for (final m in result.medicines) {
      m.include = identical(m, napa);
    }
    final plan = planAdditions(result.medicines, result.suggestedSlots);
    expect(plan.length, 2, reason: '1+0+1 -> morning compartment + night compartment');

    final repo = MedicinesRepository(api);
    final ids = <int>[];
    for (final item in plan) {
      final created = await repo.create({
        'member_id': member.id,
        'name': napa.name,
        'strength': napa.strength,
        'kind': 'oral',
        'slot': item.slot,
        'times': [for (final t in item.times) defaultClock[t]],
        'days': [0, 1, 2, 3, 4, 5, 6],
        'dose_text': '${item.amount} tablet',
        'meal': napa.meal,
      });
      expect(created.medicine.slot, item.slot);
      ids.add(created.medicine.id);
    }
    final page = await repo.page(member.id);
    expect(page.medicines.where((m) => m.name == 'Napa').map((m) => m.slot).toSet(), {1, member.box!.slotCount});
    for (final id in ids) {
      await repo.delete(id);
    }
  }, skip: server.isEmpty);

  test('logout ends the token', () async {
    await api.post('/auth/logout');
    try {
      await api.get('/me');
      fail('token should be gone');
    } on ApiException catch (e) {
      expect(e.isUnauthorized, isTrue);
    }
  }, skip: server.isEmpty);
}
