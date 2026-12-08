import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const String _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');

String _defaultBaseUrl() {
  if (_configuredBaseUrl.isNotEmpty) {
    return _configuredBaseUrl;
  }

  if (kIsWeb) {
    return 'http://localhost:8000';
  }

  return 'http://10.0.2.2:8000';
}

import '../config/api_config.dart';

class AuthApiException implements Exception {
  final String message;
  final int? statusCode;

  const AuthApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AuthApi {
  final http.Client _client;
  final String baseUrl;

  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = (baseUrl ?? _defaultBaseUrl()).replaceFirst(RegExp(r'/$'), '');

  Uri _uri(String endpoint) {
    return Uri.parse('$baseUrl/api-authentication/v1/$endpoint/');
  }

  Map<String, String> _headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return {};
    }

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
    } on FormatException {
      throw const AuthApiException('Format respons server tidak valid.');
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

    final nonFieldErrors = data['non_field_errors'];

    if (nonFieldErrors is List && nonFieldErrors.isNotEmpty) {
      return nonFieldErrors.first.toString();
    }

    return data['detail']?.toString() ??
        data['message']?.toString() ??
        'Permintaan gagal. Silakan coba lagi.';
  }

  Map<String, dynamic> _ensureSuccess(http.Response response) {
    final data = _decode(response);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthApiException(
        _errorMessage(data),
        statusCode: response.statusCode,
      );
    }

    return data;
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    final response = await _client
        .post(
          _uri(endpoint),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    return _ensureSuccess(response);
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required bool privacyConsent,
  }) async {
    final response = await _post('register', {
      'username': username,
      'email': email,
      'password1': password,
      'password2': confirmPassword,
      'privacy_consent': privacyConsent,
    });

    if (response['success'] != true) {
      throw AuthApiException(_errorMessage(response));
    }

    return response;
  }

  Future<String> login({
    required String username,
    required String password,
  }) async {
    final response = await _post('auth/token', {
      'username': username,
      'password': password,
    });

    final token = response['token'];

    if (token is! String || token.isEmpty) {
      throw const AuthApiException('Token login tidak ditemukan.');
    }

    return token;
  }

  Future<Map<String, dynamic>> getProfile({required String token}) async {
    final response = await _client
        .get(_uri('profile'), headers: _headers(token: token))
        .timeout(const Duration(seconds: 15));

    final data = _ensureSuccess(response);

    if (data['username'] is! String || data['id'] == null) {
      throw const AuthApiException('Data profil tidak valid.');
    }

    return data;
  }

  Future<void> logout({required String token}) async {
    final response = await _client
        .post(
          _uri('auth/logout'),
          headers: _headers(token: token),
          body: jsonEncode({}),
        )
        .timeout(const Duration(seconds: 15));

    _ensureSuccess(response);
  }
}
