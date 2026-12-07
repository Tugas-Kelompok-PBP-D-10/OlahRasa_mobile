import 'package:flutter/foundation.dart';

import 'auth_api.dart';

class AuthState extends ChangeNotifier {
  static final AuthState instance = AuthState();

  final AuthApi _api;

  AuthState({AuthApi? api}) : _api = api ?? AuthApi();

  String? _token;
  Map<String, dynamic>? _profile;

  String? get token => _token;

  bool get isLoggedIn => _token != null;

  Map<String, dynamic>? get profile => _profile;

  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required bool privacyConsent,
  }) async {
    await _api.register(
      username: username,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      privacyConsent: privacyConsent,
    );
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final token = await _api.login(username: username, password: password);

    final profile = await _api.getProfile(token: token);

    _token = token;
    _profile = profile;

    notifyListeners();
  }

  Future<Map<String, dynamic>> getProfile() async {
    final token = _token;

    if (token == null) {
      throw const AuthApiException('Silakan login terlebih dahulu.');
    }

    try {
      final profile = await _api.getProfile(token: token);

      _profile = profile;
      notifyListeners();

      return profile;
    } on AuthApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        _token = null;
        _profile = null;
        notifyListeners();
      }

      rethrow;
    }
  }

  Future<void> logout() async {
    final token = _token;

    if (token == null) {
      return;
    }

    try {
      await _api.logout(token: token);
    } finally {
      _token = null;
      _profile = null;
      notifyListeners();
    }
  }
}
