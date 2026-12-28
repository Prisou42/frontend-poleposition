
import 'dart:convert';

import 'package:untitled/config/APIConfig.dart';
import 'package:untitled/services/authService.dart';

import '../services/api_service.dart';

class News {
  static const String baseUrl = '${ApiConfig.baseUrl}/news';

  final String title;
  final String? image;
  final String link;
  final String? description;

  News({
    required this.title,
    required this.link,
    this.image,
    this.description,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      title: json['title']?.toString() ?? 'Sans titre',
      image: json['image']?.toString(),
      link: json['link']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }

  static final AuthService _authService = AuthService();

  static Future<List<News>> fetchNews() async {
    // Récupération du token
    String? accessToken = await _authService.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw const ApiException(
        'Utilisateur non connecté.',
        statusCode: 401,
      );
    }

    // Première requête
    var response = await ApiService.get(
      Uri.parse(baseUrl),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    // Si le JWT a expiré, renouvellement automatique
    if (response.statusCode == 401) {
      final refreshed = await _authService.refreshToken();

      if (!refreshed) {
        throw const ApiException(
          'Session expirée. Veuillez vous reconnecter.',
          statusCode: 401,
        );
      }

      accessToken = await _authService.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw const ApiException(
          'Impossible de récupérer le nouveau token.',
          statusCode: 401,
        );
      }

      // Nouvelle tentative avec le nouveau token
      response = await ApiService.get(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );
    }

    // Vérification de la réponse HTTP
    ApiService.checkResponse(
      response,
    );

    // Décodage JSON
    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw const FormatException(
        'La réponse API doit être une liste d’actualités.',
      );
    }

    return decoded.map<News>((item) {
      return News.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}
