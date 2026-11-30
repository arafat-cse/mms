import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';

typedef SessionCallback = void Function(ApiException error);

/// Thin wrapper over Dio for `/api/v1`. Every call returns the decoded JSON or throws [ApiException].
class ApiClient {
  ApiClient({this.onUnauthorized, this.onMustChangePassword, Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                headers: {'Accept': 'application/json'},
                contentType: Headers.jsonContentType,
              ),
            );

  final Dio _dio;

  /// Called on a 401 for a logged-in request (token deleted or account switched off).
  SessionCallback? onUnauthorized;

  /// Called on a 403 with `code: must_change_password`.
  SessionCallback? onMustChangePassword;

  String _server = AppConfig.defaultServer;
  String? _token;

  /// `en` or `bn`: the website answers in this language (Accept-Language).
  String language = 'en';

  String get server => _server;
  bool get hasToken => _token != null;

  void configure({required String server, String? token}) {
    _server = server;
    _token = token;
  }

  set token(String? value) => _token = value;

  String _url(String path) => '$_server${AppConfig.apiPrefix}$path';

  Options get _options => Options(
        headers: {
          'Accept-Language': language,
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      );

  static Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    return Map.fromEntries(
      query.entries.where((e) => e.value != null && '${e.value}'.isNotEmpty),
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) => _send(
        () => _dio.get(_url(path), queryParameters: _clean(query), options: _options),
      );

  Future<dynamic> post(String path, [Object? body]) =>
      _send(() => _dio.post(_url(path), data: body, options: _options));

  Future<dynamic> put(String path, [Object? body]) =>
      _send(() => _dio.put(_url(path), data: body, options: _options));

  Future<dynamic> patch(String path, [Object? body]) =>
      _send(() => _dio.patch(_url(path), data: body, options: _options));

  Future<dynamic> delete(String path, [Object? body]) =>
      _send(() => _dio.delete(_url(path), data: body, options: _options));

  /// Uploads one file as `multipart/form-data` (prescription photo). Longer timeout: reading takes a while.
  Future<dynamic> upload(
    String path, {
    required String field,
    required List<int> bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) {
    final form = FormData.fromMap({
      field: MultipartFile.fromBytes(bytes, filename: fileName, contentType: DioMediaType(contentType.split('/').first, contentType.split('/').last)),
    });
    return _send(
      () => _dio.post(
        _url(path),
        data: form,
        options: _options.copyWith(
          contentType: Headers.multipartFormDataContentType,
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 150),
        ),
      ),
    );
  }

    /// Downloads a file (CSV export) as bytes.
  Future<Uint8List> download(String path, {Map<String, dynamic>? query}) async {
    final data = await _send(
      () => _dio.get<List<int>>(
        _url(path),
        queryParameters: _clean(query),
        options: _options.copyWith(responseType: ResponseType.bytes),
      ),
    );
    return Uint8List.fromList(List<int>.from(data as List));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      final error = _map(e, language);
      if (error.isUnauthorized && _token != null) {
        onUnauthorized?.call(error);
      } else if (error.isForbidden && error.code == 'must_change_password') {
        onMustChangePassword?.call(error);
      }
      throw error;
    }
  }

  /// Fallback texts when the website gives none (no connection, empty body). The website's own
  /// messages already come in the right language.
  static const _fallback = {
    'en': {
      'network': ApiException.networkMessage,
      '401': 'Please log in again.',
      '403': 'You are not allowed to do this.',
      '404': 'This was not found. It may have been removed.',
      '429': 'Too many attempts. Please wait a minute and try again.',
      'other': 'The website had a problem (error {status}). Please try again.',
    },
    'bn': {
      'network': 'ওয়েবসাইটে পৌঁছানো যায়নি। ইন্টারনেট সংযোগ আর ওয়েবসাইটের ঠিকানা দেখুন।',
      '401': 'আবার লগইন করুন।',
      '403': 'আপনার এটি করার অনুমতি নেই।',
      '404': 'এটি পাওয়া যায়নি। হয়তো সরানো হয়েছে।',
      '429': 'অনেকবার চেষ্টা হয়েছে। এক মিনিট পরে আবার চেষ্টা করুন।',
      'other': 'ওয়েবসাইটে সমস্যা হয়েছে (এরর {status})। আবার চেষ্টা করুন।',
    },
  };

  static ApiException _map(DioException e, String language) {
    final texts = _fallback[language] ?? _fallback['en']!;
    final response = e.response;
    if (response == null) {
      return ApiException(message: texts['network']!);
    }
    final status = response.statusCode;
    var data = response.data;
    if (data is List<int>) data = null; // a failed download: no JSON to read
    final map = data is Map ? Map<String, dynamic>.from(data) : const <String, dynamic>{};

    final errors = <String, List<String>>{};
    final rawErrors = map['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        errors['$key'] = value is List ? value.map((v) => '$v').toList() : ['$value'];
      });
    }

    var message = map['message'] is String ? map['message'] as String : '';
    if (status == 422 && errors.isNotEmpty) {
      message = errors.values.first.first;
    }
    if (message.isEmpty) {
      message = texts['$status'] ?? texts['other']!.replaceAll('{status}', '$status');
    }
    return ApiException(
      message: message,
      statusCode: status,
      code: map['code'] is String ? map['code'] as String : null,
      errors: errors,
      data: map,
    );
  }
}
