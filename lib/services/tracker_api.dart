
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/tracker_dashboard.dart';
import '../../models/cooking_history.dart';
import '../../models/nutrition_target.dart';
import 'auth_state.dart';


class TrackerApi {
  final http.Client client;

  TrackerApi({required this.client});

  Map<String, String> _headers() {
  final token = AuthState.instance.token;

  if (token == null || token.isEmpty) {
    throw Exception('Silakan login terlebih dahulu.');
  }

  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Token $token',
  };
}

  Future<Map<String, dynamic>> _get(String url) async {
    final response = await client.get(
    Uri.parse(url),
    headers: _headers(),
  ).timeout(const Duration(seconds: 15));


    if (response.statusCode == 401 ||
        response.statusCode == 403) {
      throw Exception(
        'Akses ditolak. Silakan periksa login dan izin akses.',
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil data (${response.statusCode})',
      );
    }

    return jsonDecode(
      utf8.decode(response.bodyBytes),
    ) as Map<String, dynamic>;
  }

  // GET Dashboard
  Future<TrackerDashboard> fetchDashboard() async {
    final data = await _get(
      ApiConfig.trackerDashboard,
    );

    return TrackerDashboard.fromJson(data);
  }

  // GET Cooking History
  Future<List<CookingHistory>> fetchHistory() async {
    final data = await _get(
      ApiConfig.cookingHistory,
    );

    return (data['history'] as List)
        .map((item) => CookingHistory.fromJson(item))
        .toList();
  }

  // GET Nutrition Target
  Future<NutritionTarget?> fetchNutritionTarget() async {
    final data = await _get(
      ApiConfig.nutritionTarget,
    );

    if (data['has_target'] == true) {
      return NutritionTarget.fromJson(data['target']);
    }

    return null;
  }
}
