import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'json.dart';

export 'json.dart';

Color colorFromHex(String? hex, [Color fallback = AppColors.secondary]) {
  if (hex == null) return fallback;
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  final value = int.tryParse(h, radix: 16);
  return value == null ? fallback : Color(value);
}

// ---------------------------------------------------------------- user

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isOwner,
    required this.mustChangePassword,
    this.memberId,
    this.memberName,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final bool isOwner;
  final bool mustChangePassword;

  /// Set for a member login: it sees and manages only this member.
  final int? memberId;
  final String? memberName;

  bool get isMemberLogin => memberId != null;

  factory User.fromJson(Json j) => User(
        id: asIntOr(j['id']),
        name: asStringOr(j['name']),
        email: asStringOr(j['email']),
        role: asStringOr(j['role']),
        isOwner: asBool(j['is_owner']),
        mustChangePassword: asBool(j['must_change_password']),
        memberId: asInt(j['member_id']) ?? asInt(asJson(j['member'])['id']),
        memberName: asString(asJson(j['member'])['name']),
      );
}

class Family {
  const Family({required this.id, required this.name, required this.hasDiabeticMember});

  final int id;
  final String name;
  final bool hasDiabeticMember;

  factory Family.fromJson(Json j) => Family(
        id: asIntOr(j['id']),
        name: asStringOr(j['name']),
        hasDiabeticMember: asBool(j['has_diabetic_member']),
      );
}

/// Label + colour for a status (dose, temperature, glucose level).
class StatusInfo {
  const StatusInfo({required this.key, required this.label, required this.tone});

  final String key;
  final String label;
  final Tone tone;

  factory StatusInfo.fromJson(Object? v) {
    final j = asJson(v);
    return StatusInfo(
      key: asStringOr(j['key'] ?? j['state']),
      label: asStringOr(j['label'], '—'),
      tone: toneFrom(asString(j['tone'])),
    );
  }
}

// ---------------------------------------------------------------- members and boxes

class MemberBrief {
  const MemberBrief({required this.id, required this.name, required this.color});

  final int id;
  final String name;
  final Color color;

  factory MemberBrief.fromJson(Json j) => MemberBrief(
        id: asIntOr(j['id']),
        name: asStringOr(j['name']),
        color: colorFromHex(asString(j['color'])),
      );
}

class BoxBrief {
  const BoxBrief({
    required this.id,
    required this.serial,
    required this.name,
    required this.slotCount,
    required this.status,
    required this.lastSeenAt,
    required this.tempAlarm,
    required this.timeValid,
  });

  final int id;
  final String serial;
  final String? name;
  final int slotCount;

  /// online | offline | never
  final String status;
  final DateTime? lastSeenAt;
  final bool tempAlarm;
  final bool timeValid;

  String get title => (name == null || name!.isEmpty) ? serial : '$name ($serial)';

  factory BoxBrief.fromJson(Json j) => BoxBrief(
        id: asIntOr(j['id']),
        serial: asStringOr(j['serial']),
        name: asString(j['name']),
        slotCount: asIntOr(j['slot_count'], 4),
        status: asStringOr(j['status'], 'never'),
        lastSeenAt: asDate(j['last_seen_at']),
        tempAlarm: asBool(j['temp_alarm']),
        timeValid: asBool(j['time_valid']),
      );
}

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.relation,
    required this.age,
    required this.color,
    required this.colorHex,
    required this.notes,
    required this.type,
    required this.diabetesType,
    required this.glucoseLow,
    required this.glucoseHigh,
    required this.box,
    this.login,
  });

  /// The member's own login (owner only; null = none).
  final MemberLoginInfo? login;

  final int id;
  final String name;
  final String? relation;
  final int? age;
  final Color color;
  final String? colorHex;
  final String? notes;

  /// general | diabetic
  final String type;
  final String? diabetesType;
  final int? glucoseLow;
  final int? glucoseHigh;
  final BoxBrief? box;

  bool get isDiabetic => type == 'diabetic';

  MemberBrief get brief => MemberBrief(id: id, name: name, color: color);

  factory Member.fromJson(Json j) => Member(
        id: asIntOr(j['id']),
        name: asStringOr(j['name']),
        relation: asString(j['relation']),
        age: asInt(j['age']),
        color: colorFromHex(asString(j['color'])),
        colorHex: asString(j['color']),
        notes: asString(j['notes']),
        type: asStringOr(j['type'], 'general'),
        diabetesType: asString(j['diabetes_type']),
        glucoseLow: asInt(j['glucose_low']),
        glucoseHigh: asInt(j['glucose_high']),
        box: j['box'] is Map ? BoxBrief.fromJson(asJson(j['box'])) : null,
        login: j['login'] is Map ? MemberLoginInfo.fromJson(asJson(j['login'])) : null,
      );
}

class MemberLoginInfo {
  const MemberLoginInfo({required this.id, required this.email, required this.active});

  final int id;
  final String email;
  final bool active;

  factory MemberLoginInfo.fromJson(Json j) => MemberLoginInfo(
        id: asIntOr(j['id']),
        email: asStringOr(j['email']),
        active: asBool(j['active']),
      );
}

class MemberFormOptions {
  const MemberFormOptions({
    required this.colors,
    required this.relations,
    required this.diabetesTypes,
    required this.freeBoxes,
  });

  final List<String> colors;
  final List<String> relations;
  final List<String> diabetesTypes;
  final List<BoxBrief> freeBoxes;

  factory MemberFormOptions.fromJson(Json j) => MemberFormOptions(
        colors: asStringList(j['colors']),
        relations: asStringList(j['relations']),
        diabetesTypes: asStringList(j['diabetes_types']),
        freeBoxes: asList(j['free_boxes'], BoxBrief.fromJson),
      );
}

class BoxSettings {
  const BoxSettings({
    required this.tzOffsetMin,
    required this.snoozeMinutes,
    required this.missedAfterMinutes,
    required this.syncIntervalSec,
    required this.buzzerEnabled,
    required this.tempMonitor,
    required this.tempMin,
    required this.tempMax,
  });

  final int tzOffsetMin;
  final int snoozeMinutes;
  final int missedAfterMinutes;
  final int syncIntervalSec;
  final bool buzzerEnabled;
  final bool tempMonitor;
  final double? tempMin;
  final double? tempMax;

  factory BoxSettings.fromJson(Json j) => BoxSettings(
        tzOffsetMin: asIntOr(j['tz_offset_min'], 360),
        snoozeMinutes: asIntOr(j['snooze_minutes'], 10),
        missedAfterMinutes: asIntOr(j['missed_after_minutes'], 30),
        syncIntervalSec: asIntOr(j['sync_interval_sec'], 60),
        buzzerEnabled: asBool(j['buzzer_enabled']),
        tempMonitor: asBool(j['temp_monitor']),
        tempMin: asDouble(j['temp_min']),
        tempMax: asDouble(j['temp_max']),
      );
}

class Box {
  const Box({
    required this.brief,
    required this.member,
    required this.rssi,
    required this.signal,
    required this.firmware,
    required this.lastTempC,
    required this.temperature,
    required this.slotLabels,
    required this.settings,
    required this.testPending,
    required this.canUnassign,
    required this.giveTo,
  });

  final BoxBrief brief;
  final MemberBrief? member;
  final int? rssi;
  final String? signal;
  final String? firmware;
  final double? lastTempC;
  final StatusInfo temperature;
  final List<String> slotLabels;
  final BoxSettings settings;
  final bool testPending;
  final bool canUnassign;
  final List<MemberBrief> giveTo;

  int get id => brief.id;

  factory Box.fromJson(Json j) => Box(
        brief: BoxBrief.fromJson(j),
        member: j['member'] is Map ? MemberBrief.fromJson(asJson(j['member'])) : null,
        rssi: asInt(j['rssi']),
        signal: asString(j['signal']),
        firmware: asString(j['firmware']),
        lastTempC: asDouble(j['last_temp_c']),
        temperature: StatusInfo.fromJson(j['temperature']),
        slotLabels: asStringList(j['slot_labels']),
        settings: BoxSettings.fromJson(asJson(j['settings'])),
        testPending: asBool(j['test_pending']),
        canUnassign: asBool(j['can_unassign']),
        giveTo: asList(j['give_to'], MemberBrief.fromJson),
      );
}

class TimezoneOption {
  const TimezoneOption(this.offsetMin, this.label);

  final int offsetMin;
  final String label;

  factory TimezoneOption.fromJson(Json j) =>
      TimezoneOption(asIntOr(j['offset_min']), asStringOr(j['label']));
}

// ---------------------------------------------------------------- medicines and doses

class MedicineBrief {
  const MedicineBrief({required this.id, required this.name, this.strength, required this.kind});

  final int id;
  final String name;
  final String? strength;
  final String kind;

  bool get isInsulin => kind == 'insulin';
  String get label => (strength == null || strength!.isEmpty) ? name : '$name $strength';

  factory MedicineBrief.fromJson(Json j) => MedicineBrief(
        id: asIntOr(j['id']),
        name: asStringOr(j['name']),
        strength: asString(j['strength']),
        kind: asStringOr(j['kind'], 'oral'),
      );
}

class Dose {
  const Dose({
    required this.id,
    required this.scheduleId,
    required this.member,
    required this.medicine,
    required this.slot,
    required this.slotLabel,
    required this.doseText,
    required this.insulinUnits,
    required this.insulinType,
    required this.meal,
    required this.scheduledFor,
    required this.localDate,
    required this.localTime,
    required this.status,
    required this.confirmedLocalTime,
    required this.snoozeCount,
  });

  final int id;
  final int? scheduleId;
  final MemberBrief? member;
  final MedicineBrief medicine;
  final int? slot;
  final String? slotLabel;
  final String? doseText;
  final double? insulinUnits;
  final String? insulinType;
  final String meal;
  final DateTime? scheduledFor;
  final String localDate;
  final String localTime;
  final StatusInfo status;
  final String? confirmedLocalTime;
  final int snoozeCount;

  factory Dose.fromJson(Json j) => Dose(
        id: asIntOr(j['id']),
        scheduleId: asInt(j['schedule_id']),
        member: j['member'] is Map ? MemberBrief.fromJson(asJson(j['member'])) : null,
        medicine: MedicineBrief.fromJson(asJson(j['medicine'])),
        slot: asInt(j['slot']),
        slotLabel: asString(j['slot_label']),
        doseText: asString(j['dose_text']),
        insulinUnits: asDouble(j['insulin_units']),
        insulinType: asString(j['insulin_type']),
        meal: asStringOr(j['meal'], 'any'),
        scheduledFor: asDate(j['scheduled_for']),
        localDate: asStringOr(j['local_date']),
        localTime: asStringOr(j['local_time']),
        status: StatusInfo.fromJson(j['status']),
        confirmedLocalTime: asString(j['confirmed_local_time']),
        snoozeCount: asIntOr(j['snooze_count']),
      );
}

class Schedule {
  const Schedule({
    required this.id,
    required this.medicineId,
    required this.time,
    required this.days,
    required this.daysLabel,
    required this.doseText,
    required this.insulinUnits,
    required this.meal,
    required this.startDate,
    required this.endDate,
    required this.enabled,
  });

  final int id;
  final int medicineId;
  final String time;
  final List<int> days;
  final String daysLabel;
  final String? doseText;
  final double? insulinUnits;
  final String meal;
  final String? startDate;
  final String? endDate;
  final bool enabled;

  factory Schedule.fromJson(Json j) => Schedule(
        id: asIntOr(j['id']),
        medicineId: asIntOr(j['medicine_id']),
        time: asStringOr(j['time']),
        days: asIntList(j['days']),
        daysLabel: asStringOr(j['days_label']),
        doseText: asString(j['dose_text']),
        insulinUnits: asDouble(j['insulin_units']),
        meal: asStringOr(j['meal'], 'any'),
        startDate: asString(j['start_date']),
        endDate: asString(j['end_date']),
        enabled: asBool(j['enabled']),
      );
}

class Medicine {
  const Medicine({
    required this.id,
    required this.memberId,
    required this.name,
    required this.strength,
    required this.kind,
    required this.insulinType,
    required this.notes,
    required this.slot,
    required this.slotLabel,
    required this.active,
    required this.schedules,
  });

  final int id;
  final int memberId;
  final String name;
  final String? strength;
  final String kind;
  final String? insulinType;
  final String? notes;
  final int? slot;
  final String? slotLabel;
  final bool active;
  final List<Schedule> schedules;

  bool get isInsulin => kind == 'insulin';
  String get label => (strength == null || strength!.isEmpty) ? name : '$name $strength';

  factory Medicine.fromJson(Json j) => Medicine(
        id: asIntOr(j['id']),
        memberId: asIntOr(j['member_id']),
        name: asStringOr(j['name']),
        strength: asString(j['strength']),
        kind: asStringOr(j['kind'], 'oral'),
        insulinType: asString(j['insulin_type']),
        notes: asString(j['notes']),
        slot: asInt(j['slot']),
        slotLabel: asString(j['slot_label']),
        active: asBool(j['active']),
        schedules: asList(j['schedules'], Schedule.fromJson),
      );
}

class Compartment {
  const Compartment({required this.number, required this.label, required this.contents});

  final int number;
  final String label;
  final List<String> contents;

  factory Compartment.fromJson(Json j) => Compartment(
        number: asIntOr(j['number']),
        label: asStringOr(j['label']),
        contents: asStringList(j['contents']),
      );
}

class WeekEntry {
  const WeekEntry({required this.medicineId, required this.name, required this.slot});

  final int medicineId;
  final String name;
  final int? slot;

  factory WeekEntry.fromJson(Json j) => WeekEntry(
        medicineId: asIntOr(j['medicine_id']),
        name: asStringOr(j['name']),
        slot: asInt(j['slot']),
      );
}

class WeekRow {
  const WeekRow({required this.time, required this.days});

  final String time;

  /// 7 lists, Sunday first.
  final List<List<WeekEntry>> days;

  factory WeekRow.fromJson(Json j) {
    final raw = j['days'] is List ? j['days'] as List : const [];
    return WeekRow(
      time: asStringOr(j['time']),
      days: List.generate(
        7,
        (i) => i < raw.length ? asList(raw[i], WeekEntry.fromJson) : <WeekEntry>[],
      ),
    );
  }
}

class MedicinesPage {
  const MedicinesPage({required this.member, required this.medicines, required this.week});

  final Member? member;
  final List<Medicine> medicines;
  final List<WeekRow> week;

  factory MedicinesPage.fromJson(Json j) => MedicinesPage(
        member: j['member'] is Map ? Member.fromJson(asJson(j['member'])) : null,
        medicines: asList(j['medicines'], Medicine.fromJson),
        week: asList(asJson(j['week'])['rows'], WeekRow.fromJson),
      );
}

// ---------------------------------------------------------------- board

class BoardAlert {
  const BoardAlert({required this.tone, required this.type, required this.message, this.memberId});

  final Tone tone;
  final String type;
  final String message;
  final int? memberId;

  factory BoardAlert.fromJson(Json j) => BoardAlert(
        tone: toneFrom(asString(j['tone'])),
        type: asStringOr(j['type']),
        message: asStringOr(j['message']),
        memberId: asInt(j['member_id']),
      );
}

class BoardCard {
  const BoardCard({required this.member, required this.doses, required this.taken, required this.total});

  final Member member;
  final List<Dose> doses;
  final int taken;
  final int total;

  factory BoardCard.fromJson(Json j) => BoardCard(
        member: Member.fromJson(asJson(j['member'])),
        doses: asList(j['doses'], Dose.fromJson),
        taken: asIntOr(j['taken']),
        total: asIntOr(j['total']),
      );
}

class Board {
  const Board({required this.todayText, required this.alerts, required this.cards});

  final String todayText;
  final List<BoardAlert> alerts;
  final List<BoardCard> cards;

  factory Board.fromJson(Json j) => Board(
        todayText: asStringOr(j['today_text']),
        alerts: asList(j['alerts'], BoardAlert.fromJson),
        cards: asList(j['members'], BoardCard.fromJson),
      );
}

// ---------------------------------------------------------------- history

class HistorySummary {
  const HistorySummary({
    required this.taken,
    required this.missed,
    required this.open,
    required this.onTimePercent,
    required this.total,
  });

  final int taken;
  final int missed;
  final int open;
  final num? onTimePercent;
  final int total;

  factory HistorySummary.fromJson(Json j) => HistorySummary(
        taken: asIntOr(j['taken']),
        missed: asIntOr(j['missed']),
        open: asIntOr(j['open']),
        onTimePercent: j['on_time_percent'] is num ? j['on_time_percent'] as num : asDouble(j['on_time_percent']),
        total: asIntOr(j['total']),
      );
}

class HistoryResult {
  const HistoryResult({required this.summary, required this.page, required this.from, required this.to});

  final HistorySummary summary;
  final PageOf<Dose> page;
  final String? from;
  final String? to;

  factory HistoryResult.fromJson(Json j) {
    final filters = asJson(j['filters']);
    return HistoryResult(
      summary: HistorySummary.fromJson(asJson(j['summary'])),
      page: PageOf.fromJson(j, Dose.fromJson),
      from: asString(filters['from']),
      to: asString(filters['to']),
    );
  }
}

// ---------------------------------------------------------------- diabetes

class GlucoseReading {
  const GlucoseReading({
    required this.id,
    required this.memberId,
    required this.valueMgdl,
    required this.context,
    required this.level,
    required this.localDate,
    required this.localTime,
    required this.note,
    required this.enteredBy,
  });

  final int id;
  final int memberId;
  final int valueMgdl;
  final String context;
  final StatusInfo level;
  final String localDate;
  final String localTime;
  final String? note;
  final String? enteredBy;

  factory GlucoseReading.fromJson(Json j) => GlucoseReading(
        id: asIntOr(j['id']),
        memberId: asIntOr(j['member_id']),
        valueMgdl: asIntOr(j['value_mgdl']),
        context: asStringOr(j['context'], 'random'),
        level: StatusInfo.fromJson(j['level']),
        localDate: asStringOr(j['local_date']),
        localTime: asStringOr(j['local_time']),
        note: asString(j['note']),
        enteredBy: asString(j['entered_by']),
      );
}

class GlucoseStats {
  const GlucoseStats({
    this.average,
    this.inRangePercent,
    required this.count,
    this.lowest,
    this.highest,
    required this.lowCount,
    required this.highCount,
  });

  final num? average;
  final num? inRangePercent;
  final int count;
  final int? lowest;
  final int? highest;
  final int lowCount;
  final int highCount;

  factory GlucoseStats.fromJson(Json j) => GlucoseStats(
        average: asDouble(j['average']),
        inRangePercent: asDouble(j['in_range_percent']),
        count: asIntOr(j['count']),
        lowest: asInt(j['lowest']),
        highest: asInt(j['highest']),
        lowCount: asIntOr(j['low_count']),
        highCount: asIntOr(j['high_count']),
      );
}

class DiabeticSummary {
  const DiabeticSummary({required this.member, required this.latest});

  final Member member;
  final GlucoseReading? latest;

  factory DiabeticSummary.fromJson(Json j) => DiabeticSummary(
        member: Member.fromJson(asJson(j['member'])),
        latest: j['latest'] is Map ? GlucoseReading.fromJson(asJson(j['latest'])) : null,
      );
}

class InsulinStorage {
  const InsulinStorage({
    required this.box,
    required this.monitor,
    required this.tempC,
    required this.tempMin,
    required this.tempMax,
    required this.temperature,
    required this.help,
  });

  final BoxBrief? box;
  final bool monitor;
  final double? tempC;
  final double? tempMin;
  final double? tempMax;
  final StatusInfo temperature;
  final String? help;

  factory InsulinStorage.fromJson(Json j) => InsulinStorage(
        box: j['box'] is Map ? BoxBrief.fromJson(asJson(j['box'])) : null,
        monitor: asBool(j['monitor']),
        tempC: asDouble(j['temp_c']),
        tempMin: asDouble(j['temp_min']),
        tempMax: asDouble(j['temp_max']),
        temperature: StatusInfo.fromJson(j['temperature']),
        help: asString(j['help']),
      );
}

class DiabetesOverview {
  const DiabetesOverview({
    required this.member,
    required this.latest,
    required this.stats,
    required this.insulinDoses,
    required this.otherDoses,
    required this.storage,
    required this.disclaimer,
  });

  final Member member;
  final GlucoseReading? latest;
  final GlucoseStats stats;
  final List<Dose> insulinDoses;
  final List<Dose> otherDoses;
  final InsulinStorage? storage;
  final String disclaimer;

  factory DiabetesOverview.fromJson(Json j) {
    final doses = asJson(j['doses']);
    return DiabetesOverview(
      member: Member.fromJson(asJson(j['member'])),
      latest: j['latest'] is Map ? GlucoseReading.fromJson(asJson(j['latest'])) : null,
      stats: GlucoseStats.fromJson(asJson(j['stats'])),
      insulinDoses: asList(doses['insulin'], Dose.fromJson),
      otherDoses: asList(doses['other'], Dose.fromJson),
      storage: j['storage'] is Map ? InsulinStorage.fromJson(asJson(j['storage'])) : null,
      disclaimer: asStringOr(j['disclaimer']),
    );
  }
}

class ChartPoint {
  const ChartPoint({required this.time, required this.value, required this.level});

  final DateTime time;
  final int value;
  final String level;

  factory ChartPoint.fromJson(Json j) => ChartPoint(
        // "2026-11-27T07:30" is already the member's local time: parse without converting.
        time: DateTime.tryParse(asStringOr(j['local'])) ?? DateTime(2000),
        value: asIntOr(j['value']),
        level: asStringOr(asJson(j['level'])['key'], asStringOr(j['level'])),
      );
}

class GlucoseLog {
  const GlucoseLog({
    required this.stats,
    required this.chart,
    required this.targetLow,
    required this.targetHigh,
    required this.page,
  });

  final GlucoseStats stats;
  final List<ChartPoint> chart;
  final int? targetLow;
  final int? targetHigh;
  final PageOf<GlucoseReading> page;

  factory GlucoseLog.fromJson(Json j) {
    final target = asJson(j['target']);
    return GlucoseLog(
      stats: GlucoseStats.fromJson(asJson(j['stats'])),
      chart: asList(j['chart'], ChartPoint.fromJson),
      targetLow: asInt(target['low']),
      targetHigh: asInt(target['high']),
      page: PageOf.fromJson(j, GlucoseReading.fromJson),
    );
  }
}

class GlucoseSaveResult {
  const GlucoseSaveResult({required this.reading, required this.safetyNote});

  final GlucoseReading reading;
  final String? safetyNote;

  factory GlucoseSaveResult.fromJson(Json j) => GlucoseSaveResult(
        reading: GlucoseReading.fromJson(asJson(j['reading'])),
        safetyNote: asString(j['safety_note']),
      );
}

// ---------------------------------------------------------------- family logins

class FamilyLogin {
  const FamilyLogin({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isOwner,
    required this.active,
    required this.mustChangePassword,
    this.member,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final bool isOwner;
  final bool active;
  final bool mustChangePassword;

  /// The member this login is limited to; null = the whole family.
  final MemberBrief? member;

  factory FamilyLogin.fromJson(Json j) => FamilyLogin(
        id: asIntOr(j['id']),
        name: asStringOr(j['name']),
        email: asStringOr(j['email']),
        role: asStringOr(j['role']),
        isOwner: asBool(j['is_owner']),
        active: asBool(j['active']),
        mustChangePassword: asBool(j['must_change_password']),
        member: j['member'] is Map ? MemberBrief.fromJson(asJson(j['member'])) : null,
      );
}

class TempPasswordResult {
  const TempPasswordResult({required this.login, required this.temporaryPassword, required this.message});

  final FamilyLogin login;
  final String temporaryPassword;
  final String message;

  factory TempPasswordResult.fromJson(Json j) => TempPasswordResult(
        login: FamilyLogin.fromJson(asJson(j['login'])),
        temporaryPassword: asStringOr(j['temporary_password']),
        message: asStringOr(j['message']),
      );
}
