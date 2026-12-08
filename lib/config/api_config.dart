import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
  );
  static const String _authBaseUrlOverride = String.fromEnvironment(
    'AUTH_API_URL',
  );

  static String get baseUrl {
    if (_apiBaseUrlOverride.trim().isNotEmpty) {
      return _withoutTrailingSlashes(_apiBaseUrlOverride.trim());
    }
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static String get authBaseUrl => _authBaseUrlOverride.trim().isEmpty
      ? baseUrl
      : _withoutTrailingSlashes(_authBaseUrlOverride.trim());

  static String _withoutTrailingSlashes(String value) =>
      value.replaceFirst(RegExp(r'/+$'), '');

  static String get csrfUrl => '$authBaseUrl/api-authentication/v1/csrf/';

  static String get recipeList => '$baseUrl/recipe/api/recipes/';
  static String get spoonacularSearch =>
      '$baseUrl/recipe/api/spoonacular/search/';
  static String get submitRecipe => '$baseUrl/recipe/api/recipes/submit/';
  static String get votingBookmarks => '$baseUrl/api-voting/v1/bookmarks/';

  static String recipeDetail(int id) => '$baseUrl/recipe/api/recipes/$id/';

  static String spoonacularDetail(int id) =>
      '$baseUrl/recipe/api/spoonacular/recipes/$id/';

  static String recipeInteractions(int id) =>
      '$baseUrl/recipe/api/recipes/$id/interactions/';

  static String recordRecipeView(int id) =>
      '$baseUrl/recipe/api/recipes/$id/interactions/view/';

  static String completeRecipe(int id) =>
      '$baseUrl/recipe/api/recipes/$id/interactions/complete/';

  static String completeSpoonacularRecipe(int id) =>
      '$baseUrl/recipe/api/spoonacular/recipes/$id/complete/';

  static String recipeVote(int id) =>
      '$baseUrl/api-voting/v1/recipes/$id/vote/';

  static String recipeBookmark(int id) =>
      '$baseUrl/api-voting/v1/recipes/$id/bookmark/';

  static String get trackerDashboard => '$baseUrl/tracker/api/dashboard/';
  static String get cookingHistory => '$baseUrl/tracker/api/history/';
  static String get nutritionTarget => '$baseUrl/tracker/api/nutrition-target/';

  static String get inventori => '$baseUrl/api-inventori/v1/inventori/';
}
