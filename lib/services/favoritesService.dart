
import 'dart:convert';

import '../config/APIConfig.dart';
import 'authService.dart';
import 'api_service.dart';

class FavoritesService {
  final AuthService _authService = AuthService();

  static const String baseUrl = ApiConfig.baseUrl;

  // Récupérer le token et préparer les headers
  Future<Map<String, String>> _getHeaders() async {
    final accessToken = await _authService.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw const ApiException(
        'Utilisateur non authentifié.',
        statusCode: 401,
      );
    }

    return {
      'Authorization': 'Bearer $accessToken',
      'Content-Type': 'application/json',
    };
  }

  // Récupérer tous les favoris
  Future<Map<String, dynamic>> getFavorites() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/favorites'),
      headers: await _getHeaders(),
    );

    ApiService.checkResponse(
      response,
    );

    return Map<String, dynamic>.from(
      jsonDecode(response.body),
    );
  }

  // Ajouter un pilote
  Future<void> addDriver(int driverId) async {
    try {
      final response = await ApiService.post(
        Uri.parse('$baseUrl/favorites/drivers/$driverId'),
        headers: await _getHeaders(),
      );

      print('ADD DRIVER STATUS: ${response.statusCode}');
      print('ADD DRIVER BODY: ${response.body}');

      ApiService.checkResponse(
        response,
      );
    } catch (e) {
      print('ADD DRIVER ERROR: $e');
      rethrow;
    }
  }

  // Supprimer un pilote
  Future<void> removeDriver(int driverId) async {
    final response = await ApiService.delete(
      Uri.parse('$baseUrl/favorites/drivers/$driverId'),
      headers: await _getHeaders(),
    );

    ApiService.checkResponse(
      response    );
  }

  // Ajouter une écurie
  Future<void> addTeam(int teamId) async {
    try {
      final response = await ApiService.post(
        Uri.parse('$baseUrl/favorites/teams/$teamId'),
        headers: await _getHeaders(),
      );

      print('ADD TEAM STATUS: ${response.statusCode}');
      print('ADD TEAM BODY: ${response.body}');

      ApiService.checkResponse(
        response      );
    } catch (e) {
      print('ADD TEAM ERROR: $e');
      rethrow;
    }
  }

  // Supprimer une écurie
  Future<void> removeTeam(int teamId) async {
    final response = await ApiService.delete(
      Uri.parse('$baseUrl/favorites/teams/$teamId'),
      headers: await _getHeaders(),
    );

    ApiService.checkResponse(
      response    );
  }

  // Vérifier si la configuration initiale est terminée
  Future<bool> getSetupStatus() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/favorites/setup-status'),
      headers: await _getHeaders(),
    );

    ApiService.checkResponse(
      response
    );

    final data = jsonDecode(response.body);

    return data['completed'] == true;
  }

  // Terminer la configuration
  Future<void> completeSetup() async {
    final response = await ApiService.post(
      Uri.parse('$baseUrl/favorites/setup-completed'),
      headers: await _getHeaders(),
    );

    ApiService.checkResponse(
      response    );
  }

  // Récupérer tous les pilotes disponibles
  Future<List<Map<String, dynamic>>> getAllDrivers() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/api/drivers'),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Récupérer toutes les écuries disponibles
  Future<List<Map<String, dynamic>>> getAllTeams() async {
    final response = await ApiService.get(
      Uri.parse('$baseUrl/api/teams'),
    );

    ApiService.checkResponse(
      response    );

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
