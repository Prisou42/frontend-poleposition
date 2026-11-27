
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:untitled/config/APIConfig.dart';
import 'package:untitled/services/authService.dart';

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

    if (accessToken == null) {
      throw Exception('Utilisateur non connecté.');
    }

    // Première requête
    var response = await http.get(
      Uri.parse(baseUrl),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    // Si le JWT a expiré, renouvellement automatique
    if (response.statusCode == 401) {
      final refreshed = await _authService.refreshToken();

      if (!refreshed) {
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      }

      accessToken = await _authService.getAccessToken();

      if (accessToken == null) {
        throw Exception('Impossible de récupérer le nouveau token.');
      }

      // Nouvelle tentative
      response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur ${response.statusCode} lors du chargement des actualités.',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw const FormatException(
        'La réponse API doit être une liste d actualités.',
      );
    }

    return decoded.map<News>((item) {
      return News.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}


