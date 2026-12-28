
import 'dart:convert';

import '../config/APIConfig.dart';
import 'api_service.dart';

class DriverService {
  static Future<List<Map<String, dynamic>>> getDrivers() async {
    final response = await ApiService.get(
      Uri.parse('${ApiConfig.baseUrl}/api/drivers'),
    );

    ApiService.checkResponse(
      response
    );

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw const ApiException(
        'Le format de la liste des pilotes est incorrect.',
      );
    }

    return decoded
        .map((driver) => Map<String, dynamic>.from(driver))
        .toList();
  }
}
