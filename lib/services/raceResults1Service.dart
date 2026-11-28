
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/APIConfig.dart';
import '../models/raceDetails.dart';

class RaceDetailsService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<RaceDetails> getRaceDetails(
      int season,
      int round,
      ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/races/$season/$round'),
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Impossible de récupérer le GP');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    return RaceDetails.fromJson(data);
  }
}
