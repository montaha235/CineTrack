import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WatchlistBackendService {
  static const String baseUrl =
'http://10.0.2.2:8080/api/watchlist';
  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    print('===== JWT TEST =====');
  print('Token exists: ${token != null}');
  print('Token length: ${token?.length ?? 0}');
  print('Token starts correctly: ${token?.startsWith('Bearer ') == false}');
  print('====================');

    if (token == null || token.isEmpty) {
      throw Exception('Veuillez vous connecter.');
    }

    return token;
  }

  static Future<Map<String, String>> getHeaders({
    bool jsonContent = false,
  }) async {
    final token = await getToken();

    return {
      'Authorization': 'Bearer $token',
      if (jsonContent) 'Content-Type': 'application/json',
    };
  }

  static Future<List<dynamic>> getWatchlist() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: await getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'Erreur chargement Watchlist: ${response.statusCode}',
    );
  }

  static Future<Map<String, dynamic>> addToWatchlist(
    Map<String, dynamic> item,
  ) async {
    final data = Map<String, dynamic>.from(item);
    data.remove('userId');

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: await getHeaders(jsonContent: true),
      body: jsonEncode(data),
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'Erreur ajout Watchlist: ${response.statusCode}',
    );
  }

  static Future<Map<String, dynamic>> updateWatchlistItem(
    int id, {
    String? status,
    double? userRating,
    String? review,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: await getHeaders(jsonContent: true),
      body: jsonEncode({
        if (status != null) 'status': status,
        if (userRating != null) 'userRating': userRating,
        if (review != null) 'review': review,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'Erreur modification: ${response.statusCode}',
    );
  }

  static Future<void> deleteWatchlistItem(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: await getHeaders(),
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Erreur suppression: ${response.statusCode}',
      );
    }
  }
}
