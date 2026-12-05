import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:olahrasa_mobile/models/bahan.dart';
import '../../config/api_config.dart';

class InventoriApi {
  final http.Client client;

  InventoriApi({required this.client});

  Future<List<Bahan>> getBahans() async {
    final response = await http.get(
      Uri.parse(ApiConfig.inventori),
      headers: {
        'Authorization': 'Token dc3df05be702af34599cc7dea02cb9671c39a06a',
        'Accept': 'application/json',
      }
    ).timeout(Duration(seconds: 15));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
        .map((item) => Bahan.fromJson(item as Map<String, dynamic>))
        .toList();
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Unauthorized error. Make sure you\'re logged in');
    } else {
      throw Exception('Oops! Something went wrong.');
    }
  }
}