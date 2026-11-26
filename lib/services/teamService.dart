
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/APIConfig.dart';

class Teamservice {
  static Future<List<Map<String, dynamic>>> getTeams() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/teams'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((team) => Map<String, dynamic>.from(team))
          .toList();
    }

    throw Exception(
      'Impossible de récupérer les teams : ${response.statusCode}',
    );
  }
}
