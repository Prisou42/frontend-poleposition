
import 'dart:convert';

import '../config/APIConfig.dart';
import 'api_service.dart';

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

    final response = await ApiService.get(url);

    ApiService.checkResponse(
      response    );

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        'La réponse reçue du serveur est incorrecte.',
      );
    }

    final rawResults = decoded['results'];

    if (rawResults is! List) {
      throw ApiException(
        'Les résultats des qualifications sprint sont indisponibles.',
      );
    }

    return rawResults;
  }
}
