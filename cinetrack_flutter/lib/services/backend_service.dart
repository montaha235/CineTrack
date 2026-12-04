import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BackendService {
  static const String baseUrl =
'http://10.0.2.2:8080/api/movies';
  // Récupérer le JWT Token
  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token == null || token.isEmpty) {
      throw Exception('Veuillez vous connecter avant de continuer.');
    }

    return token;
  }

  // Headers avec JWT
  static Future<Map<String, String>> getHeaders({
    bool jsonContent = false,
  }) async {
    final token = await getToken();

    return {
      'Authorization': 'Bearer $token',
      if (jsonContent) 'Content-Type': 'application/json',
    };
  }

  // 1. Récupérer tous les films
  static Future<List<dynamic>> getAllMovies() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: await getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Erreur chargement films: ${response.statusCode}',
      );
    }
  }

  // 2. Récupérer un film par ID
  static Future<Map<String, dynamic>> getMovieById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$id'),
      headers: await getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Film introuvable: ${response.statusCode}');
    }
  }

  // 3. Ajouter un film
  static Future<Map<String, dynamic>> addMovie(
      Map<String, dynamic> movie) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: await getHeaders(jsonContent: true),
      body: jsonEncode(movie),
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Erreur ajout film: ${response.statusCode}',
      );
    }
  }

  // 4. Modifier un film
  static Future<Map<String, dynamic>> updateMovie(
      int id, Map<String, dynamic> movie) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: await getHeaders(jsonContent: true),
      body: jsonEncode(movie),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Erreur modification: ${response.statusCode}',
      );
    }
  }

  // 5. Supprimer un film
  static Future<bool> deleteMovie(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: await getHeaders(),
    );

    if (response.statusCode == 204) {
      return true;
    } else {
      throw Exception(
        'Erreur suppression: ${response.statusCode}',
      );
    }
  }

  // 6. Rechercher un film
  static Future<List<dynamic>> searchMovies(String title) async {
    final uri = Uri.parse('$baseUrl/search').replace(
      queryParameters: {'title': title},
    );

    final response = await http.get(
      uri,
      headers: await getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Erreur recherche: ${response.statusCode}',
      );
    }
  }
}
