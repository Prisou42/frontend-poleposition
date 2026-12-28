
import 'dart:convert';

import '../config/APIConfig.dart';
import 'api_service.dart';

class ScheduleService {
  static const String baseUrl = ApiConfig.baseUrl;

  static Future<List<Map<String, dynamic>>> getSchedule() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/races'),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map((race) => Map<String, dynamic>.from(race))
        .toList();
  }
}
