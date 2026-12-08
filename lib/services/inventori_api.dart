import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:olahrasa_mobile/models/bahan.dart';

import '../../config/api_config.dart';

class InventoriApi {
  final http.Client client;

  InventoriApi({required this.client});

  Future<List<Bahan>> getBahans() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.inventori),
          headers: {
            'Authorization': 'Token dc3df05be702af34599cc7dea02cb9671c39a06a',
            'Accept': 'application/json',
          },
        )
        .timeout(Duration(seconds: 15));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((item) => Bahan.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Pastikan Anda sudah login.');
    } else {
      throw Exception('Maaf! Terjadi kesalahan.');
    }
  }

  Future<Bahan> addBahan(String name, int stock) async {
    final Bahan bahan = Bahan(name: name, stock: stock);
    final response = await http.post(
      Uri.parse(ApiConfig.inventori),
      headers: <String, String>{
        'Authorization': 'Token dc3df05be702af34599cc7dea02cb9671c39a06a',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(bahan),
    );

    if (response.statusCode == 201) {
      return Bahan.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Pastikan Anda sudah login.');
    } else {
      throw Exception('Gagal menambahkan bahan.');
    }
  }

  Future<void> deleteBahan(String id) async {
    final String url = ApiConfig.inventori;
    final response = await http.delete(
      Uri.parse('$url$id/'),
      headers: <String, String>{
        'Authorization': 'Token dc3df05be702af34599cc7dea02cb9671c39a06a',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Pastikan Anda sudah login.');
    }
    if (response.statusCode != 204) {
      throw Exception('Gagal menghapus bahan.');
    }
  }

  Future<void> updateBahan(String id, String name, int stock) async {
    final String url = ApiConfig.inventori;
    final Bahan bahan = Bahan(name: name, stock: stock);
    final response = await http.patch(
      Uri.parse('$url$id/'),
      headers: {
        'Authorization': 'Token dc3df05be702af34599cc7dea02cb9671c39a06a',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(bahan),
    );

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Pastikan Anda sudah login.');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal menyimpan perubahan.');
    }
  }
}
