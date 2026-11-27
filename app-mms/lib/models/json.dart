/// Small, forgiving JSON readers (the website sends ints as strings sometimes, nulls often).
typedef Json = Map<String, dynamic>;

Json asJson(Object? v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

int? asInt(Object? v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v');
}

int asIntOr(Object? v, [int fallback = 0]) => asInt(v) ?? fallback;

double? asDouble(Object? v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse('$v');
}

String? asString(Object? v) => v == null ? null : '$v';

String asStringOr(Object? v, [String fallback = '']) => v == null ? fallback : '$v';

bool asBool(Object? v) => v == true || v == 1 || v == '1' || v == 'true';

DateTime? asDate(Object? v) {
  if (v == null || '$v'.isEmpty) return null;
  return DateTime.tryParse('$v')?.toLocal();
}

List<T> asList<T>(Object? v, T Function(Json) parse) {
  if (v is! List) return <T>[];
  return v.whereType<Map>().map((e) => parse(Map<String, dynamic>.from(e))).toList();
}

List<int> asIntList(Object? v) =>
    v is List ? v.map(asInt).whereType<int>().toList() : <int>[];

List<String> asStringList(Object? v) =>
    v is List ? v.where((e) => e != null).map((e) => '$e').toList() : <String>[];

/// A paginated list from the website.
class PageOf<T> {
  const PageOf({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasNext => currentPage < lastPage;
  bool get hasPrevious => currentPage > 1;

  factory PageOf.fromJson(Json json, T Function(Json) parse) {
    final meta = asJson(json['meta']);
    return PageOf(
      items: asList(json['data'], parse),
      currentPage: asIntOr(meta['current_page'], 1),
      lastPage: asIntOr(meta['last_page'], 1),
      total: asIntOr(meta['total']),
    );
  }
}
