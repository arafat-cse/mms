import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartmms/core/network/api_exception.dart';
import 'package:smartmms/core/reminders/dose_notifier.dart';
import 'package:smartmms/core/reminders/reminder_settings.dart';
import 'package:smartmms/core/reminders/voice_reminders.dart';
import 'package:smartmms/core/storage/session_storage.dart';
import 'package:smartmms/core/theme/app_theme.dart';
import 'package:smartmms/core/reminders/local_reminders.dart';
import 'package:smartmms/core/utils/labels.dart';
import 'package:smartmms/features/prescription/prescription_data.dart';
import 'package:smartmms/l10n/app_localizations.dart';
import 'package:smartmms/models/models.dart';

/// Parsing of the shapes in API.md, with the same example values.
void main() {
  group('models', () {
    test('Dose parses status, slot and local time', () {
      final dose = Dose.fromJson({
        'id': 10,
        'schedule_id': 4,
        'member': {'id': 2, 'name': 'Father', 'color': '#2563eb'},
        'medicine': {'id': 1, 'name': 'Metformin', 'strength': '500 mg', 'kind': 'oral'},
        'slot': 1,
        'slot_label': 'Morning',
        'dose_text': '1 tablet',
        'insulin_units': null,
        'meal': 'after_meal',
        'scheduled_for': '2026-11-27T02:00:00Z',
        'local_date': '2026-11-27',
        'local_time': '08:00',
        'status': {'key': 'confirmed', 'label': 'Taken', 'tone': 'green'},
        'confirmed_at': '2026-11-27T02:03:00Z',
        'confirmed_local_time': '08:03',
        'snooze_count': 0,
      });
      expect(dose.medicine.label, 'Metformin 500 mg');
      expect(dose.slot, 1);
      expect(dose.localTime, '08:00');
      expect(dose.status.tone, Tone.green);
      expect(dose.member!.name, 'Father');
    });

    test('Member with and without a box', () {
      final m = Member.fromJson({
        'id': 2,
        'name': 'Father',
        'type': 'diabetic',
        'glucose_low': '70',
        'box': {'id': 3, 'serial': 'SMMS-0001', 'slot_count': 4, 'status': 'online'},
      });
      expect(m.isDiabetic, isTrue);
      expect(m.glucoseLow, 70);
      expect(m.box!.status, 'online');
      expect(Member.fromJson({'id': 1, 'name': 'Mother', 'box': null}).box, isNull);
    });

    test('Week rows always have 7 days', () {
      final row = WeekRow.fromJson({
        'time': '08:00',
        'days': [
          [
            {'medicine_id': 1, 'name': 'Metformin', 'slot': 1},
          ],
        ],
      });
      expect(row.days.length, 7);
      expect(row.days.first.single.name, 'Metformin');
      expect(row.days.last, isEmpty);
    });

    test('Paginated list', () {
      final page = PageOf.fromJson({
        'data': [
          {'id': 1, 'name': 'A', 'email': 'a@x.com'},
        ],
        'meta': {'current_page': 1, 'last_page': 3, 'total': 51},
      }, FamilyLogin.fromJson);
      expect(page.items.single.email, 'a@x.com');
      expect(page.hasNext, isTrue);
      expect(page.hasPrevious, isFalse);
    });
  });

  group('helpers', () {
    test('website address is normalised', () {
      expect(SessionStorage.normalizeServer('smartmms.com/'), 'https://smartmms.com');
      expect(SessionStorage.normalizeServer('http://10.0.2.2:8000/api/v1'), 'http://10.0.2.2:8000');
    });

    test('field errors match array items', () {
      const e = ApiException(message: 'x', statusCode: 422, errors: {
        'times.0': ['The time is not valid.'],
      });
      expect(e.field('times'), 'The time is not valid.');
      expect(e.hasAny(['name', 'times']), isTrue);
    });

    test('Bangla digits', () {
      expect(toBanglaDigits('08:30'), '০৮:৩০');
      expect(toBanglaDigits('Box 12'), 'Box ১২');
    });

    for (final lang in ['en', 'bn']) {
      testWidgets('labels in $lang', (tester) async {
        late BuildContext ctx;
        await tester.pumpWidget(MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(builder: (c) {
            ctx = c;
            return const SizedBox();
          }),
        ));
        if (lang == 'en') {
          expect(Labels.days(ctx, [0, 1, 2, 3, 4, 5, 6]), 'Every day');
          expect(Labels.days(ctx, [3, 1]), 'Mon, Wed');
          expect(Labels.units(ctx, 8), '8 units');
          expect(Labels.units(ctx, 7.5), '7.5 units');
          expect(Labels.relation(ctx.l, 'mother'), 'Mother');
        } else {
          expect(Labels.days(ctx, [0, 1, 2, 3, 4, 5, 6]), 'প্রতিদিন');
          expect(Labels.days(ctx, [3, 1]), 'সোম, বুধ');
          expect(Labels.units(ctx, 8), '৮ ইউনিট');
          expect(Labels.relation(ctx.l, 'mother'), 'মা');
          expect(ctx.n('08:00'), '০৮:০০');
        }
        // Parameters keep the order they have in the sentence (min before max, low before high).
        final l = ctx.l;
        expect(l.safeRange('2', '8'), contains('2–8'));
        expect(l.target('70', '180'), contains('70–180'));
        expect(l.settingsSummary('5', '30', 'X', '60'), allOf(contains('5'), contains('X'), contains('60')));
        expect(l.settingsSummary('5', '30', 'X', '60').indexOf('5'), lessThan(l.settingsSummary('5', '30', 'X', '60').indexOf('X')));
        // Anything the family typed stays as typed.
        expect(Labels.relation(ctx.l, 'Chacha'), 'Chacha');
      });
    }
  });

  group('prescription scan', () {
    test('amounts: ½, 1½, 1/2, Bangla digits', () {
      expect(parseAmount('½'), 0.5);
      expect(parseAmount('1½'), 1.5);
      expect(parseAmount('1/2'), 0.5);
      expect(parseAmount('১০'), 10);
      expect(parseAmount('abc'), isNull);
    });

    test('1+0+1 becomes one entry per compartment; same compartment and amount share one entry', () {
      final napa = DraftMedicine.fromJson({
        'name': 'Napa',
        'doses': [
          {'time': 'morning', 'amount': '1', 'unit': 'tablet'},
          {'time': 'night', 'amount': '1', 'unit': 'tablet'},
        ],
      });
      final four = {'morning': 1, 'noon': 2, 'evening': 3, 'night': 4};
      final plan = planAdditions([napa], four);
      expect(plan.map((p) => [p.slot, p.times]).toList(), [
        [1, ['morning']],
        [4, ['night']],
      ]);

      // Two-compartment box: evening and night share compartment 2.
      final three = DraftMedicine(name: 'X', amounts: {'morning': '1', 'evening': '1', 'night': '1'});
      final two = planAdditions([three], {'morning': 1, 'noon': 1, 'evening': 2, 'night': 2});
      expect(two.map((p) => [p.slot, p.times]).toList(), [
        [1, ['morning']],
        [2, ['evening', 'night']],
      ]);

      // Different amounts never share one entry (one dose text each); no box: no compartment.
      final insulin = DraftMedicine(name: 'Mixtard', form: 'insulin', amounts: {'morning': '10', 'night': '8'});
      final noBox = planAdditions([insulin], const {});
      expect(noBox.map((p) => [p.slot, p.times, p.amount]).toList(), [
        [null, ['morning'], '10'],
        [null, ['night'], '8'],
      ]);

      // Unticked medicines are skipped.
      expect(planAdditions([DraftMedicine(name: 'Y', include: false, amounts: {'morning': '1'})], four), isEmpty);
    });
  });

  group('reminders', () {
    test('settings default to on, with the phone sound, and copyWith changes one thing', () {
      const s = ReminderSettings();
      expect([s.enabled, s.sound, s.vibrate, s.soundId], [true, true, true, 'default']);
      final quiet = s.copyWith(sound: false);
      expect([quiet.enabled, quiet.sound, quiet.soundId], [true, false, 'default']);
      expect(s.copyWith(soundId: 'bell').soundId, 'bell');
    });

    test('every sound has a name in both languages and a file or a phone sound', () {
      for (final code in ['en', 'bn']) {
        final l = lookupAppLocalizations(Locale(code));
        final names = {l.soundDefault, l.soundAlarm, l.soundChime, l.soundBell, l.soundBeep};
        expect(names.length, 5);
      }
      expect(reminderSoundIds, ['default', 'alarm', 'chime', 'bell', 'beep']);
    });

    test('widget texts keep their {placeholders} for the Kotlin side', () {
      final l = lookupAppLocalizations(const Locale('bn'));
      expect(l.widgetMore('{n}'), contains('{n}'));
      expect(l.widgetLastTaken('{medicine}', '{time}'), allOf(contains('{medicine}'), contains('{time}')));
    });
  });

  group('own voice reminders', () {
    test('part of the day from the hour', () {
      expect([for (final h in [4, 11, 12, 15, 16, 19, 20, 23, 0, 3]) VoiceReminders.slotForHour(h)],
          ['morning', 'morning', 'noon', 'noon', 'evening', 'evening', 'night', 'night', 'night', 'night']);
    });

    test('a saved voice gets its own alarm channel; a new voice gets a new channel', () {
      final l = lookupAppLocalizations(const Locale('en'));
      const s = ReminderSettings();
      final plain = DoseNotifier.channelFor(s, l, slot: 'morning');
      final a = DoseNotifier.channelFor(s, l, slot: 'morning', voice: const VoiceClip(uri: 'content://a', name: 'x', version: 1));
      final b = DoseNotifier.channelFor(s, l, slot: 'morning', voice: const VoiceClip(uri: 'content://b', name: 'x', version: 2));
      expect(plain.id, isNot(a.id));
      expect(a.id, isNot(b.id));
      expect(a.sound, isA<UriAndroidNotificationSound>());
      // Sound switched off: no voice either.
      expect(DoseNotifier.channelFor(s.copyWith(sound: false), l, slot: 'morning', voice: const VoiceClip(uri: 'content://a', name: 'x', version: 1)).playSound, isFalse);
    });

    test('voice texts exist in both languages', () {
      for (final code in ['en', 'bn']) {
        final l = lookupAppLocalizations(Locale(code));
        expect({l.voiceMorning, l.voiceNoon, l.voiceEvening, l.voiceNight}.length, 4);
        expect(l.voiceHelp, isNotEmpty);
      }
    });
  });

  group('clock with AM / PM', () {
    test('English', () {
      expect(Labels.clockText('08:00', 'en'), '8:00 AM');
      expect(Labels.clockText('13:05', 'en'), '1:05 PM');
      expect(Labels.clockText('00:30', 'en'), '12:30 AM');
      expect(Labels.clockText('12:00', 'en'), '12:00 PM');
      expect(Labels.clockText('22:00', 'en'), '10:00 PM');
      expect(Labels.clockText(null, 'en'), '');
    });

    test('Bangla: part of the day and Bangla digits', () {
      expect(Labels.clockText('08:00', 'bn'), 'সকাল ৮:০০');
      expect(Labels.clockText('13:00', 'bn'), 'দুপুর ১:০০');
      expect(Labels.clockText('17:15', 'bn'), 'বিকাল ৫:১৫');
      expect(Labels.clockText('19:00', 'bn'), 'সন্ধ্যা ৭:০০');
      expect(Labels.clockText('22:00', 'bn'), 'রাত ১০:০০');
      expect(Labels.clockText('01:00', 'bn'), 'রাত ১:০০');
    });
  });

  group('phone reminders', () {
    Dose dose(int id, String at, {String status = 'pending'}) => Dose.fromJson({
          'id': id,
          'medicine': {'id': 1, 'name': 'Napa', 'strength': '500 mg', 'kind': 'oral'},
          'slot': 1,
          'dose_text': '1 tablet',
          'scheduled_for': at,
          'local_time': '08:00',
          'status': {'key': status, 'label': '', 'tone': 'gray'},
        });

    test('one reminder per member and minute; past and closed doses get none', () {
      final from = DateTime.utc(2026, 12, 1, 6, 0);
      final items = [
        ReminderDose(dose(1, '2026-12-01T08:00:00Z'), 7, 'Rahima'),
        ReminderDose(dose(2, '2026-12-01T08:00:30Z'), 7, 'Rahima'), // same minute, same member
        ReminderDose(dose(3, '2026-12-01T08:00:00Z'), 8, 'Karim'), // other member
        ReminderDose(dose(4, '2026-12-01T05:00:00Z'), 7, 'Rahima'), // already past
        ReminderDose(dose(5, '2026-12-01T09:00:00Z', status: 'confirmed'), 7, 'Rahima'), // closed
        ReminderDose(dose(6, '2026-12-02T08:00:00Z'), 7, 'Rahima'), // tomorrow
      ];
      final groups = LocalReminders.groupByMemberAndTime(items, from);
      expect(groups.length, 3);
      expect(groups.first.doses.map((d) => d.dose.id).toList()..sort(), [1, 2]);
      expect(groups.map((g) => g.at.day).toList(), [1, 1, 2]);
      expect(LocalReminders.body(groups.first, 'en'), contains('Rahima · 8:00 AM'));
      expect(LocalReminders.body(groups.first, 'bn'), contains('সকাল ৮:০০'));
    });
  });
}
