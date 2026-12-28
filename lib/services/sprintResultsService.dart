
import 'dart:convert';
import 'package:flutter/widgets.dart';

import '../config/APIConfig.dart';
import 'api_service.dart';

class SprintResultsService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<List<dynamic>> getResults(int season, int round) async {
    final url = Uri.parse(
      '$baseUrl/races/$season/$round/sprint-results',
    );

    final response = await ApiService.get(url);

    debugPrint('SPRINT RESULTS : ${response.body}');

    ApiService.checkResponse(
      response    );

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic> ||
        data['results'] is! List) {
      throw const ApiException(
        'Le format des résultats Sprint reçu du serveur est invalide.',
      );
    }

    return data['results'] as List<dynamic>;
  }
}
