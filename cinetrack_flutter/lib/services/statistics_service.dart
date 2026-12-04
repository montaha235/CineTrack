import 'package:http/http.dart' as http;
import 'watchlist_backend_service.dart';

class StatisticsService {
static const String baseUrl =
    'http://10.0.2.2:8080/api/statistics';
  static Future<double> getMoyenne() async {
    final headers = await WatchlistBackendService.getHeaders();

    final response = await http.get(
      Uri.parse('$baseUrl/moyenne'),
      headers: headers,
    );

    print('===== TEST MOYENNE =====');
    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');
    print('========================');

    if (response.statusCode == 200) {
      return double.parse(response.body.trim());
    }

    throw Exception(
      'Erreur moyenne: ${response.statusCode} - ${response.body}',
    );
  }

  static Future<String> getRepartition() async {
    final headers = await WatchlistBackendService.getHeaders();

    print('===== TEST REPARTITION =====');
    print('URL: $baseUrl/repartition');
    print(
      'Authorization header exists: '
      '${headers.containsKey('Authorization')}',
    );

    final response = await http.get(
      Uri.parse('$baseUrl/repartition'),
      headers: headers,
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');
    print('============================');

    if (response.statusCode == 200) {
      return response.body;
    }

    throw Exception(
      'Erreur répartition: ${response.statusCode} - ${response.body}',
    );
  }
}
