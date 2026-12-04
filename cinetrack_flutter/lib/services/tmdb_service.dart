import 'dart:convert';
import 'package:http/http.dart' as http;

class TmdbService {
  // IMPORTANT : remplace cette valeur par la même clé API TMDB
  // que tu utilisais déjà dans ton ancien fichier.
  static const String _apiKey = '7d2141feace7134e7d5ec3f9a97c4450';

  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String backdropBaseUrl = 'https://image.tmdb.org/t/p/w780';

  Future<List<dynamic>> getPopularMovies() async {
    return _getList('/movie/popular');
  }

  Future<List<dynamic>> getPopularSeries() async {
    return _getList('/tv/popular');
  }

  Future<List<dynamic>> _getList(String endpoint) async {
    final url = Uri.parse(
      '$_baseUrl$endpoint?api_key=$_apiKey&language=fr-FR&page=1',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['results'] ?? [];
    }

    throw Exception('Erreur de chargement : ${response.statusCode}');
  }

  Future<List<dynamic>> searchMoviesAndSeries(String query) async {
    if (query.trim().isEmpty) return [];

    final url = Uri.parse(
      '$_baseUrl/search/multi'
      '?api_key=$_apiKey'
      '&language=fr-FR'
      '&query=${Uri.encodeQueryComponent(query)}'
      '&page=1',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List<dynamic>;

      return results.where((item) {
        return item['media_type'] == 'movie' ||
            item['media_type'] == 'tv';
      }).toList();
    }

    throw Exception('Erreur de recherche : ${response.statusCode}');
  }

  // Détails d'un film ou d'une série
  Future<Map<String, dynamic>> getDetails(
    int id,
    String mediaType,
  ) async {
    final url = Uri.parse(
      '$_baseUrl/$mediaType/$id'
      '?api_key=$_apiKey&language=fr-FR',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Impossible de charger les détails');
  }
}
