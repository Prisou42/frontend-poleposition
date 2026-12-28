import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../config/APIConfig.dart';
import 'api_service.dart';

class TeamService {
  static Future<List<Map<String, dynamic>>> getTeams() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/teams');

    final response = await ApiService.get(uri);

    debugPrint('TEAMS STATUS: ${response.statusCode}');
    debugPrint('TEAMS BODY: ${response.body}');

    ApiService.checkResponse(
      response    );

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw const ApiException(
        'Le format des équipes reçu du serveur est incorrect.',
      );
    }

    return decoded
        .map((team) => Map<String, dynamic>.from(team))
        .toList();
  }
}

