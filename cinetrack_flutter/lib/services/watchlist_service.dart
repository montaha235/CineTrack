import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WatchlistService {
  static const String _storageKey = 'cinetrack_watchlist';

  Future<List<Map<String, dynamic>>> getWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);

    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  Future<void> addToWatchlist(Map<String, dynamic> movie) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getWatchlist();

    final id = movie['id'];

    final alreadyExists = items.any(
      (item) => item['id'] == id,
    );

    if (alreadyExists) return;

    items.add({
      'id': id,
      'title': movie['title'] ?? movie['name'] ?? 'Sans titre',
      'poster_path': movie['poster_path'],
      'media_type': movie['media_type'] ?? 'movie',
      'status': 'À voir',
      'rating': 0.0,
      'review': '',
    });

    await prefs.setString(_storageKey, jsonEncode(items));
  }

  Future<void> updateStatus(int id, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getWatchlist();

    final index = items.indexWhere((item) => item['id'] == id);

    if (index != -1) {
      items[index]['status'] = status;
      await prefs.setString(_storageKey, jsonEncode(items));
    }
  }

  Future<void> updateReview(
    int id,
    double rating,
    String review,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getWatchlist();

    final index = items.indexWhere((item) => item['id'] == id);

    if (index != -1) {
      items[index]['rating'] = rating;
      items[index]['review'] = review;

      await prefs.setString(_storageKey, jsonEncode(items));
    }
  }

  Future<void> removeFromWatchlist(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getWatchlist();

    items.removeWhere((item) => item['id'] == id);

    await prefs.setString(_storageKey, jsonEncode(items));
  }
}
