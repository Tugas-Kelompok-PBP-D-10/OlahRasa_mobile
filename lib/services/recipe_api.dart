import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../config/api_config.dart';
import '../models/recipe_models.dart';

class RecipeApiException implements Exception {
  final String message;
  final int? statusCode;

  const RecipeApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class RecipeApi {
  final http.Client _client;
  final Uri _baseUri;

  RecipeApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUri = Uri.parse(baseUrl ?? ApiConfig.baseUrl);

  Uri _endpoint(String path) => _baseUri.resolve(path);

  Future<List<Recipe>> fetchRecipes() async {
    final response = await _client
        .get(
          _endpoint('recipe/api/recipes/'),
          headers: const {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 20));
    final payload = _decodeResponse(response);
    final rawRecipes = payload is List
        ? payload
        : payload is Map<String, dynamic>
        ? payload['results']
        : null;

    if (rawRecipes is! List) {
      throw const RecipeApiException(
        'Format daftar resep dari server tidak valid.',
      );
    }

    return rawRecipes
        .whereType<Map>()
        .map((item) => Recipe.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  Future<Recipe> fetchRecipe(int id, {bool spoonacular = false}) async {
    final path = spoonacular
        ? 'recipe/api/spoonacular/recipes/$id/'
        : 'recipe/api/recipes/$id/detail/';
    final response = await _client
        .get(_endpoint(path), headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    var payload = _decodeResponse(response);
    if (payload is Map<String, dynamic> && payload['data'] is Map) {
      payload = Map<String, dynamic>.from(payload['data'] as Map);
    }
    if (payload is! Map<String, dynamic>) {
      throw const RecipeApiException(
        'Format detail resep dari server tidak valid.',
      );
    }
    if (spoonacular) {
      payload.putIfAbsent('source_type', () => 'spoonacular');
      payload.putIfAbsent('source_name', () => 'Spoonacular');
    }
    return Recipe.fromJson(payload);
  }

  Future<List<Recipe>> searchSpoonacular(String query) async {
    final uri = _endpoint('recipe/api/spoonacular/search/')
        .replace(queryParameters: {'q': query.trim(), 'offset': '0'});
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 25));
    final payload = _decodeResponse(response);
    if (payload is! Map<String, dynamic> || payload['results'] is! List) {
      throw const RecipeApiException(
        'Format hasil pencarian resep tidak valid.',
      );
    }

    return (payload['results'] as List)
        .whereType<Map>()
        .map((item) {
          final result = Map<String, dynamic>.from(item);
          result['source_type'] = 'spoonacular';
          result['source_name'] = 'Spoonacular';
          result['image_url'] = result['image'];
          return Recipe.fromJson(result);
        })
        .toList(growable: false);
  }

  String? imageUrlFor(Recipe recipe) {
    final path = recipe.imageUrl ?? recipe.image;
    if (path == null || path.isEmpty) return null;
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme && uri.hasAuthority) return path;
    return _baseUri.resolve(path).toString();
  }

  Future<void> submitRecipe({
    required CookieRequest session,
    required String submissionId,
    required String title,
    required String description,
    required int servings,
    required List<Map<String, dynamic>> ingredients,
    required List<String> instructions,
    XFile? image,
  }) async {
    await session.init();
    if (!session.loggedIn) {
      throw const RecipeApiException(
        'Masuk ke akun terlebih dahulu untuk mengirim resep.',
      );
    }

    final request =
        http.MultipartRequest('POST', _endpoint('recipe/api/recipes/submit/'))
          ..headers.addAll(session.headers)
          ..headers['Accept'] = 'application/json'
          ..headers['Referer'] = _baseUri.resolve('/').toString()
          ..fields.addAll({
            'submission_id': submissionId,
            'title': title.trim(),
            'description': description.trim(),
            'servings': servings.toString(),
            'ingredients': jsonEncode(ingredients),
            'instructions': instructions.join('\n'),
          });

    // Django memerlukan token CSRF di samping cookie sesi untuk POST.
    final csrfToken = session.cookies['csrftoken']?.value;
    if (csrfToken != null && csrfToken.isNotEmpty) {
      request.headers['X-CSRFToken'] = csrfToken;
    }

    if (image != null) {
      final imageBytes = await image.readAsBytes();
      if (imageBytes.length > 5 * 1024 * 1024) {
        throw const RecipeApiException('Ukuran foto maksimal 5 MB.');
      }
      final extension = image.name.split('.').last.toLowerCase();
      if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
        throw const RecipeApiException('Gunakan foto JPG, PNG, atau WebP.');
      }
      request.files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: image.name),
      );
    }

    final streamedResponse = await _client
        .send(request)
        .timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamedResponse);
    final payload = _decodeResponse(response);
    if (payload is Map<String, dynamic> && payload['success'] == true) return;
    throw RecipeApiException(
      _errorMessage(payload) ?? 'Resep belum berhasil disimpan. Coba lagi.',
      statusCode: response.statusCode,
    );
  }

  dynamic _decodeResponse(http.Response response) {
    dynamic payload;
    try {
      payload = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      payload = null;
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RecipeApiException(
        _errorMessage(payload) ?? _statusMessage(response.statusCode),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  String? _errorMessage(dynamic payload) {
    if (payload is! Map) return null;
    final error = payload['error'];
    if (error is Map && error['message'] is String) {
      return error['message'] as String;
    }
    if (payload['detail'] is String) return payload['detail'] as String;
    final errors = payload['errors'];
    if (errors is Map) {
      for (final messages in errors.values) {
        if (messages is List) {
          for (final message in messages) {
            if (message is String) return message;
          }
        }
      }
    }
    return null;
  }

  String _statusMessage(int statusCode) {
    if (statusCode == 401 || statusCode == 403) {
      return 'Sesi login tidak berlaku. Masuk kembali lalu coba lagi.';
    }
    return 'Gagal menghubungi server resep ($statusCode).';
  }

  void close() => _client.close();
}
