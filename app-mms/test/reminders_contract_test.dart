// The calls behind the phone reminders and the widget buttons, against a real website with demo data
// (throwaway database!):
//   flutter test test/reminders_contract_test.dart --dart-define=API_TEST_SERVER=http://127.0.0.1:8765
import 'package:flutter_test/flutter_test.dart';
import 'package:smartmms/core/network/api_client.dart';
import 'package:smartmms/core/network/api_exception.dart';
import 'package:smartmms/models/models.dart';

const server = String.fromEnvironment('API_TEST_SERVER');

void main() {
  test('upcoming doses, then Taken and Missed exactly like the widget and notification buttons', () async {
    final api = ApiClient()..configure(server: server);
    final login = asJson(await api.post('/auth/login', {
      'email': 'owner@smartmms.test',
      'password': 'password',
      'device_name': 'reminders test',
    }));
    api.token = asString(login['token']);

    // The next two days: used for the phone's own alarms and for the widget.
    final upcoming = asJson(await api.get('/doses/upcoming'));
    final doses = asList(upcoming['doses'], Dose.fromJson);
    expect(doses, isNotEmpty);
    for (final d in doses) {
      expect(d.status.key, anyOf('pending', 'snoozed', 'due'));
      expect(d.scheduledFor, isNotNull);
      expect(d.member, isNotNull);
      expect(d.localTime, matches(RegExp(r'^\d\d:\d\d$')));
    }

    // A dose more than an hour away cannot be closed yet: the website says so (422), never "not found".
    final far = doses.last;
    try {
      await api.post('/doses/${far.id}/confirm');
      fail('too early must be refused');
    } on ApiException catch (e) {
      expect(e.statusCode, 422);
    }

    // The doses that are due now are on the board (same ones the widget shows amber).
    final board = Board.fromJson(asJson(await api.get('/board')));
    final due = [
      for (final card in board.cards)
        for (final d in card.doses)
          if (d.status.key == 'due' || d.status.key == 'snoozed') d,
    ];
    if (due.length >= 2) {
      // Taken: the dose closes. The same button twice (the box or another phone was faster) is fine.
      final taken = Dose.fromJson(asJson(await api.post('/doses/${due[0].id}/confirm')));
      expect(taken.status.key, 'confirmed');
      expect(Dose.fromJson(asJson(await api.post('/doses/${due[0].id}/confirm'))).status.key, 'confirmed');

      // Missed on another dose.
      final missed = Dose.fromJson(asJson(await api.post('/doses/${due[1].id}/miss')));
      expect(missed.status.key, 'missed');

      // Closed doses are not in the list of upcoming doses any more.
      final after = asList(asJson(await api.get('/doses/upcoming'))['doses'], Dose.fromJson).map((d) => d.id);
      expect(after, isNot(contains(due[0].id)));
      expect(after, isNot(contains(due[1].id)));
    } else {
      markTestSkipped('The demo data has no dose due right now.');
    }

    // A dose that does not exist is "not found" (the message the family saw on an old website).
    try {
      await api.post('/doses/99999999/confirm');
      fail('should be 404');
    } on ApiException catch (e) {
      expect(e.statusCode, 404);
    }
  }, skip: server.isEmpty);
}
