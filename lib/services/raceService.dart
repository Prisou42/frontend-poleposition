
import 'dart:convert';

import '../models/races.dart';
import 'api_service.dart';

class RacesService {
  static const String baseUrl =
      'https://poleposition-api.onrender.com';

  Future<List<Race>> getRaces({required int season}) async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/races/$season'),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    final races = data.map((item) {
      return Race.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();

    races.sort((a, b) => a.round.compareTo(b.round));

    return races;
  }

  static String imageUrl(String path) {
    if (path.isEmpty) return '';

    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    return '$baseUrl${path.startsWith('/') ? '' : '/'}$path';
  }
}
