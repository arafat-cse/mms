import 'package:intl/intl.dart';

/// Plain-language labels, same words as the website.
class Labels {
  Labels._();

  static const dayShort = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  static String meal(String meal) => switch (meal) {
        'before_meal' => 'Before meal',
        'after_meal' => 'After meal',
        _ => 'Any time',
      };

  static const meals = {'any': 'Any time', 'before_meal': 'Before meal', 'after_meal': 'After meal'};

  static const insulinTypes = {
    'rapid': 'Rapid-acting',
    'short': 'Short-acting',
    'intermediate': 'Intermediate',
    'long': 'Long-acting',
    'mixed': 'Mixed',
  };

  static String insulinType(String? t) => t == null ? '' : (insulinTypes[t] ?? t);

  static const diabetesTypes = {
    'type1': 'Type 1',
    'type2': 'Type 2',
    'gestational': 'Gestational',
    'other': 'Other',
  };

  static String diabetesType(String? t) => t == null ? '' : (diabetesTypes[t] ?? t);

  static const glucoseContexts = {
    'fasting': 'Fasting',
    'before_meal': 'Before meal',
    'after_meal': 'After meal',
    'bedtime': 'Bedtime',
    'random': 'Any other time',
  };

  static String glucoseContext(String c) => glucoseContexts[c] ?? c;

  static String days(List<int> days) {
    if (days.length == 7) return 'Every day';
    if (days.isEmpty) return 'No days';
    final sorted = [...days]..sort();
    return sorted.map((d) => dayShort[d]).join(', ');
  }

  static String units(double? u) {
    if (u == null) return '';
    final text = u == u.roundToDouble() ? u.toInt().toString() : u.toString();
    return '$text units';
  }

  static String doseText(String? doseText, double? units) =>
      units != null ? Labels.units(units) : (doseText ?? '');

  /// "5 min ago", "3 h ago", "12 Nov 14:05".
  static String ago(DateTime? time) {
    if (time == null) return 'never';
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return DateFormat('d MMM HH:mm').format(time);
  }

  static String ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static String niceDate(String ymd) {
    final d = DateTime.tryParse(ymd);
    return d == null ? ymd : DateFormat('EEE, d MMM yyyy').format(d);
  }

  static String hm(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static String number(num? v, {int decimals = 0}) {
    if (v == null) return '—';
    return decimals == 0 ? v.round().toString() : v.toStringAsFixed(decimals);
  }
}
