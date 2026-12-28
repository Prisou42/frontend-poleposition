import 'dart:convert';

import '../models/race_results.dart';
import '../config/APIConfig.dart';
import 'api_service.dart';

class RaceResultsService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<List<RaceResult>> getRaceResults(
    int season,
    int round,
  ) async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/races/$season/$round/results'),
    );

    ApiService.checkResponse(
      response    );

    final Map<String, dynamic> data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw const ApiException(
        'Impossible de récupérer les résultats de course.',
      );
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
