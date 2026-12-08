import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'auth_state.dart';
import '../config/api_config.dart';

class DjangoApiException implements Exception {
  const DjangoApiException({required this.statusCode, required this.message});

  final int statusCode;
  final String message;

  bool get requiresAuthentication =>
      statusCode == 401 ||
      (statusCode == 403 &&
          (message.toLowerCase().contains('credentials were not provided') ||
              message.toLowerCase().contains('login') ||
              message.toLowerCase().contains('silakan masuk')));

  @override
  String toString() => message;
}

class DjangoApiClient {
  DjangoApiClient({
    required this.session,
    http.Client? client,
    String? baseUrl,
    String? csrfUrl,
  }) : _client = client ?? _sharedClient,
       baseUrl = baseUrl ?? ApiConfig.baseUrl,
       csrfUrl = csrfUrl ?? ApiConfig.csrfUrl;

  static final http.Client _sharedClient = http.Client();

  final CookieRequest session;
  final http.Client _client;
  final String baseUrl;
  final String csrfUrl;

  Future<bool> get hasSession async {
    return AuthState.instance.isLoggedIn;
  }

  Future<dynamic> getJson(
    String url, {
    Map<String, String>? queryParameters,
  }) async {
    await session.init();
    final response = await _client
        .get(_uri(url, queryParameters), headers: _headers())
        .timeout(const Duration(seconds: 20));
    return _decodeResponse(response);
  }

  Future<dynamic> postJson(String url, Map<String, dynamic> body) async {
    await _prepareCsrf();
    final response = await _client
        .post(
          _uri(url),
          headers: _mutationHeaders(json: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    return _decodeResponse(response);
  }

  Future<dynamic> postMultipart(
    String url, {
    required Map<String, String> fields,
    List<int>? imageBytes,
    String? imageName,
  }) async {
    await _prepareCsrf();
    final request = http.MultipartRequest('POST', _uri(url))
      ..headers.addAll(_mutationHeaders());
    request.fields.addAll(fields);
    if (imageBytes != null && imageName != null) {
      request.files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: imageName),
      );
    }
    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 30));
    return _decodeResponse(await http.Response.fromStream(streamed));
  }

  Future<void> delete(String url) async {
    await _prepareCsrf();
    final response = await _client
        .delete(_uri(url), headers: _mutationHeaders())
        .timeout(const Duration(seconds: 20));
    await _decodeResponse(response);
  }

  Uri _uri(String url, [Map<String, String>? queryParameters]) {
    final parsed = Uri.parse(url.startsWith('http') ? url : '$baseUrl$url');
    return queryParameters == null || queryParameters.isEmpty
        ? parsed
        : parsed.replace(queryParameters: queryParameters);
  }

  Map<String, String> _headers({bool json = false}) {
    final token = AuthState.instance.token;

    return {
      'Accept': 'application/json',

      if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',

      if (json) 'Content-Type': 'application/json; charset=UTF-8',
    };
  }

  Map<String, String> _mutationHeaders({bool json = false}) {
    return _headers(json: json);
  }

  String _cookieHeader() {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final entries = session.cookies.entries.where((entry) {
      final expiry = entry.value.expireTimestamp;
      return expiry == null || now < expiry;
    });
    return entries
        .map((entry) => '${entry.key}=${entry.value.value}')
        .join('; ');
  }

  Future<void> _prepareCsrf() async {
    final token = AuthState.instance.token;

    if (token != null && token.isNotEmpty) {
      return;
    }

    await session.init();
    try {
      final response = await _client
          .get(_uri(csrfUrl), headers: _headers())
          .timeout(const Duration(seconds: 15));
      final data = await _decodeResponse(response);
      final token = data is Map ? data['csrf_token']?.toString() : null;
      final cookieToken = session.cookies['csrftoken']?.value;
      final csrf = token?.isNotEmpty == true ? token : cookieToken;
      if (csrf == null || csrf.isEmpty) {
        throw const DjangoApiException(
          statusCode: 403,
          message: 'Token keamanan CSRF tidak tersedia.',
        );
      }
      session.headers['X-CSRFToken'] = csrf;
    } on DjangoApiException {
      final cookieToken = session.cookies['csrftoken']?.value;
      if (cookieToken == null || cookieToken.isEmpty) rethrow;
      session.headers['X-CSRFToken'] = cookieToken;
    }
  }

  Future<dynamic> _decodeResponse(http.Response response) async {
    dynamic data;
    final body = utf8.decode(response.bodyBytes);
    if (body.trim().isNotEmpty) {
      try {
        data = jsonDecode(body);
      } on FormatException {
        data = null;
      }
    }
    await _captureCookies(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DjangoApiException(
        statusCode: response.statusCode,
        message: _messageFrom(data, response.statusCode),
      );
    }
    if (body.trim().isNotEmpty && data == null) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format respons server tidak valid.',
      );
    }
    return data;
  }

  String _messageFrom(dynamic data, int statusCode) {
    if (data is Map) {
      final error = data['error'];
      if (error is Map && error['message'] is String) {
        return error['message'] as String;
      }
      if (data['detail'] is String) return data['detail'] as String;
      if (data['message'] is String) return data['message'] as String;
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        return first.toString();
      }
    }
    switch (statusCode) {
      case 400:
        return 'Periksa kembali data yang dikirim.';
      case 401:
        return 'Silakan masuk untuk melanjutkan.';
      case 403:
        return 'Akses ditolak. Periksa sesi dan token keamanan.';
      case 404:
        return 'Data atau endpoint tidak ditemukan.';
      case 500:
        return 'Server mengalami gangguan. Coba lagi nanti.';
      default:
        return 'Permintaan gagal (HTTP $statusCode).';
    }
  }

  Future<void> _captureCookies(http.Response response) async {
    final raw = response.headers['set-cookie'];
    if (raw == null || raw.isEmpty) return;

    final normalized = raw
        .replaceAll(RegExp(r'expires=.+?;', caseSensitive: false), '')
        .replaceAll(RegExp(r',\s*(?=[A-Za-z0-9_]+=)'), '\n');
    for (final line in normalized.split('\n')) {
      final parts = line.split(';');
      if (parts.isEmpty) continue;
      final pair = parts.first.trim();
      final equals = pair.indexOf('=');
      if (equals <= 0) continue;
      final name = pair.substring(0, equals).trim();
      final value = pair.substring(equals + 1).trim();
      int? maxAge;
      for (final part in parts.skip(1)) {
        final trimmed = part.trim();
        if (trimmed.toLowerCase().startsWith('max-age=')) {
          maxAge = int.tryParse(trimmed.substring(8));
          break;
        }
      }
      if (maxAge == 0) {
        session.cookies.remove(name);
      } else {
        final expiresAt = maxAge == null
            ? null
            : DateTime.now().millisecondsSinceEpoch ~/ 1000 + maxAge;
        session.cookies[name] = Cookie(name, value, expiresAt);
      }
    }

    final cookieHeader = _cookieHeader();
    if (cookieHeader.isEmpty) {
      session.headers.remove('cookie');
    } else {
      session.headers['cookie'] = cookieHeader;
    }
    session.loggedIn = session.cookies['sessionid'] != null;
    await session.persist(jsonEncode(session.cookies));
  }
}
