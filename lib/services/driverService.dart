
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/apiConfig.dart';

class DriverService {
  static Future<List<Map<String, dynamic>>> getDrivers() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/drivers'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((driver) => Map<String, dynamic>.from(driver))
          .toList();
    }

    throw Exception(
      'Impossible de récupérer les pilotes : ${response.statusCode}',
    );
  }
}
