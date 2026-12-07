class ApiConfig {
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
  );

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const String authBaseUrl = String.fromEnvironment(
    'AUTH_API_URL',
    defaultValue: _apiBaseUrlOverride == ''
        ? 'http://127.0.0.1:8001'
        : _apiBaseUrlOverride,
  );
  static const String csrfUrl = '$authBaseUrl/api-authentication/v1/csrf/';

  static const String recipeList = '$baseUrl/recipe/api/recipes/';
  static const String spoonacularSearch =
      '$baseUrl/recipe/api/spoonacular/search/';
  static const String submitRecipe = '$baseUrl/recipe/api/recipes/submit/';
  static const String votingBookmarks = '$baseUrl/api-voting/v1/bookmarks/';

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

  // Buat Tracker dulu ya
  static const String trackerDashboard = '$baseUrl/tracker/api/dashboard/';

  static const String cookingHistory = '$baseUrl/tracker/api/history/';

  static const String nutritionTarget =
      '$baseUrl/tracker/api/nutrition-target/';

  // Inventori
  static const String inventori = '$baseUrl/api-inventori/v1/inventori/';
}
