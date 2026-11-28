
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/race_results.dart';
import '../config/APIConfig.dart';

class RaceResultsService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<List<RaceResult>> getRaceResults(
      int season,
      int round,
      ) async {
    final response = await http
        .get(
      Uri.parse('$baseUrl/races/$season/$round/results'),
    )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur résultats de course : ${response.statusCode}',
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception('Impossible de récupérer les résultats');
    }

    final List<dynamic> results = data['results'] ?? [];

    return results
        .map(
          (item) => RaceResult.fromJson(
        item as Map<String, dynamic>,
      ),
    )
        .toList();
  }
}


