
import 'dart:convert';

import 'package:untitled/models/constructorStanding.dart';

import '../models/driverStanding.dart';
import 'api_service.dart';

class StandingsService {
  static const String baseUrl =
      'https://poleposition-api.onrender.com';

  Future<List<DriverStanding>> getDriversStandings() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/drivers-standings'),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map(
          (item) => DriverStanding.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  Future<List<ConstructorStanding>> getConstructorsStandings() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/constructors-standings'),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map(
          (item) => ConstructorStanding.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  static String imageUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return '';
    }

    final value = path.trim();

    // Si c'est déjà une URL complète
    if (value.startsWith('http://') ||
        value.startsWith('https://')) {
      return value;
    }

    // Les drapeaux des constructeurs
    return '$baseUrl/flags1/$value.webp';
  }
}
