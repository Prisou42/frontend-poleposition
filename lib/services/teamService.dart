
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/APIConfig.dart';

class TeamService {
  static Future<List<Map<String, dynamic>>> getTeams() async {
  final uri = Uri.parse('${ApiConfig.baseUrl}/api/teams');

  final response = await http.get(uri);

  debugPrint('TEAMS STATUS: ${response.statusCode}');
  debugPrint('TEAMS BODY: ${response.body}');

  if (response.statusCode == 200) {
    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Le format des équipes est incorrect.');
    }

    return decoded
        .map((team) => Map<String, dynamic>.from(team))
        .toList();
  }

  throw Exception(
    'Impossible de récupérer les teams : ${response.statusCode}',
  );
}
}
