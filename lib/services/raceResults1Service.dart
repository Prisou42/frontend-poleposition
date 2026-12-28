
import 'dart:convert';

import '../config/APIConfig.dart';
import '../models/raceDetails.dart';
import 'api_service.dart';

class RaceDetailsService {
  static const String baseUrl = ApiConfig.baseUrl;

  Future<RaceDetails> getRaceDetails(
    int season,
    int round,
  ) async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/races/$season/$round'),
    );

    ApiService.checkResponse(
      response    );

    final Map<String, dynamic> data = jsonDecode(response.body);

    return RaceDetails.fromJson(data);
  }
}
