import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../models/models.dart';

/// Times of day in box order.
const scanTimes = ['morning', 'noon', 'evening', 'night'];

/// Default clock time per time of day (same as the wizard's quick buttons).
const defaultClock = {'morning': '08:00', 'noon': '13:00', 'evening': '20:00', 'night': '22:00'};

/// One medicine on the review screen. Mutable: the family edits it before adding.
class DraftMedicine {
  DraftMedicine({
    this.include = true,
    this.name = '',
    this.strength = '',
    this.form = 'tablet',
    this.insulinType = 'not_insulin',
    Map<String, String>? amounts,
    this.unit = 'tablet',
    this.meal = 'any',
    this.durationDays = 0,
    this.ongoing = false,
    this.confidence = 'high',
    this.rawText = '',
    this.note = '',
    this.byHand = false,
  }) : amounts = amounts ?? {};

  bool include;
  String name;
  String strength;
  String form;
  String insulinType;

  /// time of day → amount ("1", "½", "10"). A time that is not in the map is not taken.
  final Map<String, String> amounts;
  String unit;
  String meal;
  int durationDays;
  bool ongoing;
  String confidence;
  String rawText;
  String note;

  /// Added on the review screen, not read from the photo.
  final bool byHand;

  bool get isInsulin => form == 'insulin';

  factory DraftMedicine.fromJson(Json j) {
    final amounts = <String, String>{};
    var unit = 'tablet';
    for (final d in asList(j['doses'], (x) => x)) {
      final time = asStringOr(d['time']);
      if (scanTimes.contains(time)) {
        amounts[time] = asStringOr(d['amount'], '1');
        unit = asStringOr(d['unit'], unit);
      }
    }
    final form = asStringOr(j['form'], 'tablet');
    return DraftMedicine(
      name: asStringOr(j['name']),
      strength: asStringOr(j['strength']),
      form: form,
      insulinType: asStringOr(j['insulin_type'], 'not_insulin'),
      amounts: amounts,
      unit: form == 'insulin' ? 'units' : unit,
      meal: asStringOr(j['meal'], 'any'),
      durationDays: asIntOr(j['duration_days']),
      ongoing: asBool(j['ongoing']),
      confidence: asStringOr(j['confidence'], 'low'),
      rawText: asStringOr(j['raw_text']),
      note: asStringOr(j['note']),
    );
  }
}

class ScanResult {
  const ScanResult({
    required this.medicines,
    required this.suggestedSlots,
    required this.warnings,
    this.problem,
    this.problemCode,
  });

  final List<DraftMedicine> medicines;

  /// time of day → compartment number on the member's box (empty without a box).
  final Map<String, int> suggestedSlots;
  final List<String> warnings;

  /// Set when the photo could not be read: the review screen opens in manual mode with this message.
  final String? problem;
  final String? problemCode;

  bool get manual => problem != null;

  static Map<String, int> _slots(Object? v) {
    final out = <String, int>{};
    asJson(v).forEach((k, value) {
      final n = asInt(value);
      if (n != null && scanTimes.contains(k)) out[k] = n;
    });
    return out;
  }

  factory ScanResult.fromJson(Json j) => ScanResult(
        medicines: asList(j['medicines'], DraftMedicine.fromJson),
        suggestedSlots: _slots(j['suggested_slots']),
        warnings: asStringList(j['warnings']),
      );

  /// A scan that could not read the photo still opens the review screen, for typing by hand.
  factory ScanResult.manual(ApiException e) => ScanResult(
        medicines: const [],
        suggestedSlots: _slots(e.data['suggested_slots']),
        warnings: const [],
        problem: e.message,
        problemCode: e.code,
      );
}

class PrescriptionRepository {
  PrescriptionRepository(this._api);

  final ApiClient _api;

  /// Reads the photo. Problems the family can work around (not configured, busy, not a prescription)
  /// come back as a manual-mode result; anything else (no internet, 403, 429) is thrown.
  Future<ScanResult> scan(int memberId, Uint8List jpeg) async {
    try {
      final json = await _api.upload(
        '/members/$memberId/prescription-scan',
        field: 'photo',
        bytes: jpeg,
        fileName: 'prescription.jpg',
      );
      return ScanResult.fromJson(asJson(json));
    } on ApiException catch (e) {
      const workable = {'scan_not_configured', 'scan_failed', 'not_a_prescription'};
      if (workable.contains(e.code)) return ScanResult.manual(e);
      rethrow;
    }
  }
}

final prescriptionRepositoryProvider =
    Provider<PrescriptionRepository>((ref) => PrescriptionRepository(ref.watch(apiClientProvider)));

/// One `POST /medicines` call made from the review screen.
class MedicineToAdd {
  MedicineToAdd({required this.draft, required this.slot, required this.times, required this.amount});

  final DraftMedicine draft;
  final int? slot;
  final List<String> times; // morning/noon/evening/night
  final String amount;
}

/// The box rule: one medicine entry lights one compartment, with one dose text.
/// So a `1+0+1` tablet becomes one entry in the morning compartment and one in the night compartment;
/// times that share a compartment and an amount are one entry. Without a box: grouped by amount only.
List<MedicineToAdd> planAdditions(List<DraftMedicine> drafts, Map<String, int> slots) {
  final out = <MedicineToAdd>[];
  for (final d in drafts.where((d) => d.include)) {
    final groups = <String, MedicineToAdd>{};
    for (final time in scanTimes) {
      final amount = d.amounts[time];
      if (amount == null) continue;
      final slot = slots.isEmpty ? null : slots[time];
      final key = '${slot ?? '-'}|$amount';
      final existing = groups[key];
      if (existing == null) {
        groups[key] = MedicineToAdd(draft: d, slot: slot, times: [time], amount: amount);
      } else {
        existing.times.add(time);
      }
    }
    out.addAll(groups.values);
  }
  return out;
}

/// "½" → 0.5, "1½" → 1.5, "10" → 10. Null when it is not a number.
double? parseAmount(String amount) {
  final a = amount.trim().replaceAll(',', '.');
  final digits = a.replaceAllMapped(RegExp('[০-৯]'), (m) => '${'০১২৩৪৫৬৭৮৯'.indexOf(m[0]!)}');
  if (digits == '½') return 0.5;
  if (digits.endsWith('½')) {
    final whole = double.tryParse(digits.substring(0, digits.length - 1));
    return whole == null ? null : whole + 0.5;
  }
  final fraction = RegExp(r'^(\d+)/(\d+)$').firstMatch(digits);
  if (fraction != null) {
    final b = int.parse(fraction[2]!);
    return b == 0 ? null : int.parse(fraction[1]!) / b;
  }
  return double.tryParse(digits);
}
