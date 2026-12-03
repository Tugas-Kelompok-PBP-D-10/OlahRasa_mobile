class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8001',
  );


// Buat Tracker dulu ya 
  static const String trackerDashboard =
      '$baseUrl/tracker/api/dashboard/';

  static const String cookingHistory =
      '$baseUrl/tracker/api/history/';

  static const String nutritionTarget =
      '$baseUrl/tracker/api/nutrition-target/';
}