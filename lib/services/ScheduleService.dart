
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/APIConfig.dart';

class ScheduleService {
  static const String baseUrl = ApiConfig.baseUrl;

  static Future<List<Map<String, dynamic>>> getSchedule() async {
    final response = await http.get(
      Uri.parse('$baseUrl/races'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((race) => Map<String, dynamic>.from(race))
          .toList();
    }

    throw Exception('Impossible de charger le calendrier');
  }
}
