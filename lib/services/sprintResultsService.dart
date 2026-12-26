
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../config/APIConfig.dart';

class SprintResultsService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<List<dynamic>> getResults(int season, int round) async {
    final url = Uri.parse(
      '$baseUrl/races/$season/$round/sprint-results',
    );

    final response = await http.get(url);
    debugPrint(
  'SPRINT RESULTS : ${response.body}',
);

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur HTTP ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic> ||
        data['results'] is! List) {
      throw Exception('Format des résultats Sprint invalide');
    }

    return data['results'] as List<dynamic>;
  }
}
