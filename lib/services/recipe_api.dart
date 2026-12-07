import 'dart:convert';

import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../config/api_config.dart';
import '../models/recipe_models.dart';
import 'django_api_client.dart';

class RecipeApi {
  RecipeApi({required CookieRequest session})
    : _client = DjangoApiClient(session: session);

  final DjangoApiClient _client;

  Future<bool> get hasSession => _client.hasSession;

  Future<List<Recipe>> fetchRecipes() async {
    final response = await _client.getJson(ApiConfig.recipeList);
    final rawRecipes = response is List
        ? response
        : response is Map && response['results'] is List
        ? response['results'] as List
        : null;
    if (rawRecipes == null) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format daftar resep dari server tidak sesuai.',
      );
    }
    return rawRecipes
        .whereType<Map>()
        .map(
          (row) => Recipe.fromJson(
            Map<String, dynamic>.from(row),
            baseUrl: ApiConfig.baseUrl,
          ),
        )
        .where((recipe) => recipe.id > 0 && recipe.title.isNotEmpty)
        .toList();
  }

  Future<Recipe> fetchRecipeDetail(int recipeId) async {
    final response = await _client.getJson(ApiConfig.recipeDetail(recipeId));
    if (response is! Map) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format detail resep dari server tidak sesuai.',
      );
    }
    return Recipe.fromDetailPayload(
      Map<String, dynamic>.from(response),
      baseUrl: ApiConfig.baseUrl,
    );
  }

  Future<Recipe> fetchSpoonacularDetail(int spoonacularId) async {
    final response = await _client.getJson(
      ApiConfig.spoonacularDetail(spoonacularId),
    );
    if (response is! Map) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format detail resep eksternal tidak sesuai.',
      );
    }
    return Recipe.fromDetailPayload(
      Map<String, dynamic>.from(response),
      baseUrl: ApiConfig.baseUrl,
      external: true,
    );
  }

  Future<SpoonacularSearchPage> searchSpoonacular(
    String query, {
    int offset = 0,
  }) async {
    final response = await _client.getJson(
      ApiConfig.spoonacularSearch,
      queryParameters: {'q': query, 'offset': '$offset'},
    );
    if (response is! Map || response['results'] is! List) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format hasil pencarian dari server tidak sesuai.',
      );
    }
    final recipes = (response['results'] as List)
        .whereType<Map>()
        .map(
          (row) => Recipe.fromSpoonacularSearch(
            Map<String, dynamic>.from(row),
            baseUrl: ApiConfig.baseUrl,
          ),
        )
        .where((recipe) => recipe.id > 0 && recipe.title.isNotEmpty)
        .toList();
    return SpoonacularSearchPage(
      recipes: recipes,
      hasMore: response['has_more'] == true,
      nextOffset: (response['next_offset'] as num?)?.toInt(),
    );
  }

  Future<Map<String, dynamic>> fetchInteractions(int recipeId) async {
    final response = await _client.getJson(
      ApiConfig.recipeInteractions(recipeId),
    );
    if (response is! Map) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format status interaksi resep tidak sesuai.',
      );
    }
    return Map<String, dynamic>.from(response);
  }

  Future<Map<String, dynamic>> recordView(int recipeId) async {
    final response = await _client.postJson(
      ApiConfig.recordRecipeView(recipeId),
      const {},
    );
    if (response is! Map) return const {};
    return Map<String, dynamic>.from(response);
  }

  Future<Map<String, dynamic>> completeCooking(
    int recipeId, {
    required String requestId,
    required bool external,
  }) async {
    final url = external
        ? ApiConfig.completeSpoonacularRecipe(recipeId)
        : ApiConfig.completeRecipe(recipeId);
    final response = await _client.postJson(url, {
      'confirmed': true,
      'request_id': requestId,
    });
    if (response is! Map) return const {};
    return Map<String, dynamic>.from(response);
  }

  Future<Map<String, dynamic>> submitRecipe({
    required String submissionId,
    required String title,
    required String description,
    required int servings,
    required List<Map<String, dynamic>> ingredients,
    required String instructions,
    List<int>? imageBytes,
    String? imageName,
  }) async {
    final response = await _client.postMultipart(
      ApiConfig.submitRecipe,
      fields: {
        'submission_id': submissionId,
        'title': title,
        'description': description,
        'servings': '$servings',
        'ingredients': jsonEncode(ingredients),
        'instructions': instructions,
      },
      imageBytes: imageBytes,
      imageName: imageName,
    );
    if (response is! Map) {
      throw const DjangoApiException(
        statusCode: 502,
        message: 'Format respons pengiriman resep tidak sesuai.',
      );
    }
    return Map<String, dynamic>.from(response);
  }
}
