
import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../models/news.dart';
import 'api_service.dart';

class RssService {
  static const String apiUrl =
      'https://poleposition-api.onrender.com/news';

  Future<List<News>> getArticles([String? url]) async {
    try {
      final response = await ApiService.get(
        Uri.parse(url ?? apiUrl),
      );

      debugPrint('NEWS STATUS: ${response.statusCode}');

      ApiService.checkResponse(
        response      );

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! List) {
        throw const FormatException(
          'L’API doit renvoyer une liste JSON.',
        );
      }

      return decoded.map<News>((item) {
        return News.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } catch (error) {
      debugPrint('RSS ERROR: $error');
      rethrow;
    }
  }
}
