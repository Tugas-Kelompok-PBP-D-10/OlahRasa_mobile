class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );


// Buat Tracker dulu ya 
  static const String trackerDashboard =
      '$baseUrl/tracker/api/dashboard/';

  static const String cookingHistory =
      '$baseUrl/tracker/api/history/';

  static const String nutritionTarget =
      '$baseUrl/tracker/api/nutrition-target/';

// Inventori
  static const String inventori = 
      '$baseUrl/api-inventori/v1/inventori/';
}