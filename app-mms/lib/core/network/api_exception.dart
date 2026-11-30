/// An error from the website, in a form the screens can show.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.errors = const {},
    this.data = const {},
  });

  final String message;
  final int? statusCode;

  /// `account_disabled`, `must_change_password` or null.
  final String? code;

  /// Validation errors: request field name → messages.
  final Map<String, List<String>> errors;

  /// The whole JSON body of the error (some errors carry extra data, e.g. a failed scan's compartments).
  final Map<String, dynamic> data;

  bool get isNetwork => statusCode == null;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isValidation => statusCode == 422;

  /// First message for a field, also matching array items (`times` finds `times.0`).
  String? field(String name) {
    final direct = errors[name];
    if (direct != null && direct.isNotEmpty) return direct.first;
    for (final entry in errors.entries) {
      if (entry.key.startsWith('$name.') && entry.value.isNotEmpty) {
        return entry.value.first;
      }
    }
    return null;
  }

  bool hasAny(Iterable<String> names) => names.any((n) => field(n) != null);

  static const networkMessage =
      'Could not reach the website. Check the internet connection and the website address.';

  @override
  String toString() => message;
}

/// A readable message for any error object.
String errorText(Object error) {
  if (error is ApiException) return error.message;
  return 'Something went wrong. Please try again.';
}
