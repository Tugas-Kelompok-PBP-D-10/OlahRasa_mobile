import 'dart:convert';

import 'package:pbp_django_auth/pbp_django_auth.dart';

class AuthApiException implements Exception {
  final String message;

  const AuthApiException(this.message);

  @override
  String toString() => message;
}

class AuthApi {
  final CookieRequest request;
  final String baseUrl;

  AuthApi({required this.request, String? baseUrl})
    : baseUrl =
          (baseUrl ??
                  const String.fromEnvironment(
                    'AUTH_API_URL',
                    defaultValue: 'http://127.0.0.1:8001',
                  ))
              .replaceFirst(RegExp(r'/$'), '');

  String _url(String endpoint) {
    return '$baseUrl/api-authentication/v1/$endpoint/';
  }

  Map<String, dynamic> _toMap(dynamic data) {
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw const AuthApiException('Format respons server tidak valid.');
  }

  String _errorMessage(Map<String, dynamic> data) {
    final errors = data['errors'];

    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;

      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }

      return firstError.toString();
    }

    return data['detail']?.toString() ??
        data['message']?.toString() ??
        'Permintaan gagal.Silahkan coba lagi.';
  }

  Future<void> _prepareCsrf() async {
    final response = _toMap(await request.get(_url('csrf')));

    final token = response['csrf_token'];

    if (token is! String || token.isEmpty) {
      throw const AuthApiException('Gagal mendapatkan CSRF token.');
    }

    request.headers['X-CSRFToken'] = token;
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, String> body,
  ) async {
    await _prepareCsrf();

    final response = _toMap(
      await request.postJson(_url(endpoint), jsonEncode(body)),
    );

    if (response['success'] != true) {
      throw AuthApiException(_errorMessage(response));
    }

    return response;
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    return _post('register', {
      'username': username,
      'email': email,
      'password1': password,
      'password2': confirmPassword,
    });
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await _post('login', {
      'username': username,
      'password': password,
    });

    request.loggedIn = true;

    return response;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = _toMap(await request.get(_url('profile')));

    if (response['username'] is! String || response['id'] == null) {
      request.loggedIn = false;

      throw AuthApiException(_errorMessage(response));
    }

    request.loggedIn = true;
    return response;
  }

  Future<void> logout() async {
    await _post('logout', {});

    request.loggedIn = false;
    request.jsonData.clear();
    request.cookies.clear();
    request.headers.remove('cookie');
    request.headers.remove('X-CSRFToken');

    await request.persist('{}');
  }
}
