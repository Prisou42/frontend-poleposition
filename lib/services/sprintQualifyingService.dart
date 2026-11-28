
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/APIConfig.dart';

class SprintQualifyingService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<List<dynamic>> getResults(
      int season,
      int round,
      String session,
      ) async {
    final url = Uri.parse(
      '$baseUrl/races/$season/$round/sprint-qualifying/results/$session',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur HTTP ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic> ||
        data['results'] is! List) {
      throw Exception('Format des résultats invalide');
    }

    return data['results'] as List<dynamic>;
  }

}
