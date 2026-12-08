import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../voting/models/bookmark_filters.dart';
import '../voting/models/bookmark_item.dart';
import '../voting/models/vote_summary.dart';
import '../voting/voting_gateway.dart';
import 'auth_state.dart';

/// Client API untuk modul voting dan bookmark.
///
/// Token selalu dibaca saat request dibuat, sehingga token terbaru setelah
/// login dipakai tanpa membuat ulang halaman bookmark.
class VotingApi implements VotingGateway {
  VotingApi({AuthState? authState, http.Client? client})
    : _authState = authState ?? AuthState.instance,
      _client = client ?? http.Client();

  final AuthState _authState;
  final http.Client _client;

  Map<String, String> _headers({bool json = false}) {
    final token = _authState.token;
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',
    };
  }

  Future<dynamic> _request(
    String method,
    String url, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse(url).replace(queryParameters: queryParameters);
    late final http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: _headers())
              .timeout(const Duration(seconds: 20));
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: _headers(json: true),
                body: jsonEncode(body ?? const <String, dynamic>{}),
              )
              .timeout(const Duration(seconds: 20));
        case 'DELETE':
          response = await _client
              .delete(uri, headers: _headers())
              .timeout(const Duration(seconds: 20));
        default:
          throw ArgumentError.value(method, 'method', 'Method tidak didukung');
      }
    } on VotingException {
      rethrow;
    } catch (_) {
      throw VotingException('Tidak dapat terhubung ke server. Coba lagi.');
    }

    dynamic data;
    final rawBody = utf8.decode(response.bodyBytes);
    if (rawBody.trim().isNotEmpty) {
      try {
        data = jsonDecode(rawBody);
      } on FormatException {
        throw VotingException(
          'Format respons server tidak valid.',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw VotingException(
        _messageFrom(data, response.statusCode),
        statusCode: response.statusCode,
      );
    }
    return data;
  }

  String _messageFrom(dynamic data, int statusCode) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        return first.toString();
      }
      if (data['detail'] != null) return data['detail'].toString();
      if (data['message'] != null) return data['message'].toString();
    }
    if (statusCode == 401 || statusCode == 403) {
      return 'Silakan masuk untuk melanjutkan.';
    }
    if (statusCode == 404) return 'Data atau endpoint tidak ditemukan.';
    if (statusCode == 500) return 'Server mengalami gangguan. Coba lagi nanti.';
    return 'Permintaan gagal (HTTP $statusCode).';
  }

  @override
  Future<BookmarkListResult> fetchBookmarks(
    BookmarkFilters filters, {
    int page = 1,
  }) async {
    final response = await _request(
      'GET',
      ApiConfig.votingBookmarks,
      queryParameters: filters.toQuery(page: page),
    );
    if (response is! Map) {
      throw VotingException('Format daftar bookmark dari server tidak sesuai.');
    }
    return BookmarkListResult.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<void> clearBookmarks() async {
    await _request('DELETE', ApiConfig.votingBookmarks);
  }

  @override
  Future<VoteSummary> vote(int recipeId, int value) async {
    if (value != 1 && value != -1) {
      throw VotingException('Nilai vote tidak valid.');
    }
    final response = await _request(
      'POST',
      ApiConfig.recipeVote(recipeId),
      body: {'value': value},
    );
    if (response is! Map) {
      throw VotingException('Format ringkasan vote dari server tidak sesuai.');
    }
    return VoteSummary.fromJson(Map<String, dynamic>.from(response));
  }

  /// Mengambil ringkasan vote. Endpoint ini juga dapat diakses sebelum login,
  /// tetapi respons lengkap (termasuk vote pengguna) memerlukan token.
  Future<VoteSummary> fetchVoteSummary(int recipeId) async {
    final response = await _request('GET', ApiConfig.recipeVote(recipeId));
    if (response is! Map) {
      throw VotingException('Format ringkasan vote dari server tidak sesuai.');
    }
    return VoteSummary.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<bool> toggleBookmark(int recipeId) async {
    final response = await _request(
      'POST',
      ApiConfig.recipeBookmark(recipeId),
    );
    if (response is! Map || response['bookmarked'] is! bool) {
      throw VotingException('Status bookmark dari server tidak sesuai.');
    }
    return response['bookmarked'] as bool;
  }

  /// Memeriksa status bookmark tanpa mengambil seluruh daftar bookmark.
  Future<bool> isBookmarked(int recipeId) async {
    final response = await _request('GET', ApiConfig.recipeBookmark(recipeId));
    if (response is! Map || response['bookmarked'] is! bool) {
      throw VotingException('Status bookmark dari server tidak sesuai.');
    }
    return response['bookmarked'] as bool;
  }
}
