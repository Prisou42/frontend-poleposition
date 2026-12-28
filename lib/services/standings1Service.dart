
import 'dart:convert';

import 'api_service.dart';

class Standings1Service {
  static Future<List<Map<String, dynamic>>> get1Standings() async {
    final response = await ApiService.get(
      Uri.parse(
        'https://poleposition-api.onrender.com/constructors-standings',
      ),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map((driver) => Map<String, dynamic>.from(driver))
        .toList();
  }
}
