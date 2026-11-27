
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/APIConfig.dart';
import 'authService.dart';

class FavoritesService {
  final AuthService _authService = AuthService();

  static const String baseUrl = ApiConfig.baseUrl;

  // Récupérer le token et préparer les headers
  Future<Map<String, String>> _getHeaders() async {
    final accessToken = await _authService.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Utilisateur non authentifié.');
    }

    return {
      'Authorization': 'Bearer $accessToken',
      'Content-Type': 'application/json',
    };
  }

  // Récupérer tous les favoris
  Future<Map<String, dynamic>> getFavorites() async {
    final response = await http.get(
      Uri.parse('$baseUrl/favorites'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception('Impossible de récupérer les favoris.');
  }

  // Ajouter un pilote
  // Ajouter un pilote
  Future<void> addDriver(int driverId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/favorites/drivers/$driverId'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 60));

      print('ADD DRIVER STATUS: ${response.statusCode}');
      print('ADD DRIVER BODY: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Erreur ajout pilote (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      print('ADD DRIVER ERROR: $e');
      rethrow;
    }
  }


  // Supprimer un pilote
  Future<void> removeDriver(int driverId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/favorites/drivers/$driverId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de supprimer ce pilote.');
    }
  }

  // Ajouter une écurie
  Future<void> addTeam(int teamId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/favorites/teams/$teamId'),
        headers: await _getHeaders(),
      ).timeout(const Duration(seconds: 60));

      print('ADD TEAM STATUS: ${response.statusCode}');
      print('ADD TEAM BODY: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Erreur ajout écurie (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      print('ADD TEAM ERROR: $e');
      rethrow;
    }
  }
  // Supprimer une écurie
  Future<void> removeTeam(int teamId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/favorites/teams/$teamId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de supprimer cette écurie.');
    }
  }

  // Vérifier si la configuration initiale est terminée
  Future<bool> getSetupStatus() async {
    final response = await http.get(
      Uri.parse('$baseUrl/favorites/setup-status'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['completed'] == true;
    }

    throw Exception('Impossible de vérifier la configuration.');
  }

  // Terminer la configuration (bouton Plus tard ou validation)
  Future<void> completeSetup() async {
    final response = await http.post(
      Uri.parse('$baseUrl/favorites/setup-completed'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de terminer la configuration.');
    }
  }
  // Récupérer tous les pilotes disponibles
  Future<List<Map<String, dynamic>>> getAllDrivers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/drivers'),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception('Impossible de récupérer la liste des pilotes.');
  }

// Récupérer toutes les écuries disponibles
  Future<List<Map<String, dynamic>>> getAllTeams() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/teams'),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception('Impossible de récupérer la liste des écuries.');
  }

}
