import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

const _banglaDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// "08:00" → "০৮:০০". Only digits change.
String toBanglaDigits(String s) =>
    s.replaceAllMapped(RegExp('[0-9]'), (m) => _banglaDigits[int.parse(m[0]!)]);

extension L10nContext on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);

  String get localeName => Localizations.localeOf(this).languageCode;

  bool get isBangla => localeName == 'bn';

  /// Shows numbers / times in the current language's digits.
  String n(Object? value) => isBangla ? toBanglaDigits('${value ?? ''}') : '${value ?? ''}';
}

/// Plain-language labels in the current language (codes come from the website).
class Labels {
  Labels._();

  static List<String> dayShort(AppLocalizations l) =>
      [l.daySun, l.dayMon, l.dayTue, l.dayWed, l.dayThu, l.dayFri, l.daySat];

  static Map<String, String> meals(AppLocalizations l) =>
      {'any': l.mealAny, 'before_meal': l.mealBefore, 'after_meal': l.mealAfter};

  static String meal(AppLocalizations l, String meal) => meals(l)[meal] ?? meal;

  static Map<String, String> insulinTypes(AppLocalizations l) => {
        'rapid': l.insulinRapid,
        'short': l.insulinShort,
        'intermediate': l.insulinIntermediate,
        'long': l.insulinLong,
        'mixed': l.insulinMixed,
      };

  static String insulinType(AppLocalizations l, String? t) => t == null ? '' : (insulinTypes(l)[t] ?? t);

  static Map<String, String> diabetesTypes(AppLocalizations l) => {
        'type1': l.diabetesType1,
        'type2': l.diabetesType2,
        'gestational': l.diabetesGestational,
        'other': l.diabetesOther,
      };

  static String diabetesType(AppLocalizations l, String? t) => t == null ? '' : (diabetesTypes(l)[t] ?? t);

  static Map<String, String> glucoseContexts(AppLocalizations l) => {
        'fasting': l.ctxFasting,
        'before_meal': l.ctxBeforeMeal,
        'after_meal': l.ctxAfterMeal,
        'bedtime': l.ctxBedtime,
        'random': l.ctxRandom,
      };

  static String glucoseContext(AppLocalizations l, String c) => glucoseContexts(l)[c] ?? c;

  /// Relation codes the website suggests (stored in English, lower case).
  static Map<String, String> relations(AppLocalizations l) => {
        'mother': l.relMother,
        'father': l.relFather,
        'son': l.relSon,
        'daughter': l.relDaughter,
        'grandmother': l.relGrandmother,
        'grandfather': l.relGrandfather,
        'brother': l.relBrother,
        'sister': l.relSister,
        'husband': l.relHusband,
        'wife': l.relWife,
        'other': l.relOther,
      };

  /// A known code is translated; anything the family typed is shown as typed.
  static String relation(AppLocalizations l, String? r) {
    if (r == null || r.isEmpty) return '';
    return relations(l)[r.toLowerCase()] ?? r;
  }

  static String days(BuildContext context, List<int> days) {
    final l = context.l;
    if (days.length == 7) return l.everyDay;
    if (days.isEmpty) return l.noDays;
    final names = dayShort(l);
    final sorted = [...days]..sort();
    return sorted.map((d) => names[d]).join(', ');
  }

  static String units(BuildContext context, double? u) {
    if (u == null) return '';
    final text = u == u.roundToDouble() ? u.toInt().toString() : u.toString();
    return context.l.unitsValue(context.n(text));
  }

  static String doseText(BuildContext context, String? doseText, double? units) =>
      units != null ? Labels.units(context, units) : (doseText ?? '');

  /// "5 min ago", "3 h ago", "12 Nov 14:05".
  static String ago(BuildContext context, DateTime? time) {
    final l = context.l;
    if (time == null) return l.never;
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return l.justNow;
    if (diff.inMinutes < 60) return l.minutesAgo(context.n(diff.inMinutes));
    if (diff.inHours < 24) return l.hoursAgo(context.n(diff.inHours));
    return DateFormat('d MMM HH:mm', context.localeName).format(time);
  }

  static String ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static String niceDate(BuildContext context, String ymd) {
    final d = DateTime.tryParse(ymd);
    return d == null ? ymd : DateFormat('EEE, d MMM yyyy', context.localeName).format(d);
  }

  /// "2026-11-21" → "21 Nov".
  static String shortDate(BuildContext context, String? ymd) {
    final d = DateTime.tryParse(ymd ?? '');
    return d == null ? (ymd ?? '') : DateFormat('d MMM', context.localeName).format(d);
  }

  /// "08:00" -> "8:00 AM" (English) / "সকাল ৮:০০" (Bangla). Anything that is not HH:MM is returned as is.
  static String clockText(String? hm, String lang) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch((hm ?? '').trim());
    if (m == null) return hm ?? '';
    final hour = int.parse(m[1]!) % 24;
    final minute = m[2]!;
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    if (lang == 'bn') {
      final part = hour >= 4 && hour < 12
          ? 'সকাল'
          : hour >= 12 && hour < 16
              ? 'দুপুর'
              : hour >= 16 && hour < 18
                  ? 'বিকাল'
                  : hour >= 18 && hour < 20
                      ? 'সন্ধ্যা'
                      : 'রাত';
      return '$part ${toBanglaDigits('$h12:$minute')}';
    }
    return '$h12:$minute ${hour < 12 ? 'AM' : 'PM'}';
  }

  /// A clock time as people read it: 12-hour with AM / PM (বাংলায়: সকাল, দুপুর, বিকাল, সন্ধ্যা, রাত).
  static String clock(BuildContext context, String? hm) => clockText(hm, context.localeName);

  static String hm(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static String number(BuildContext context, num? v, {int decimals = 0}) {
    if (v == null) return '—';
    return context.n(decimals == 0 ? v.round().toString() : v.toStringAsFixed(decimals));
  }
}
