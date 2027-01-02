
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:untitled/config/APIConfig.dart';
import 'package:untitled/services/api_service.dart';

class AuthService {
  static const String baseUrl = ApiConfig.baseUrl;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // ----------------------------------
  // IDENTIFIANT DE L'APPAREIL
  // ----------------------------------

  Future<String> _getDeviceId() async {
    String? deviceId = await _storage.read(key: 'device_id');

    if (deviceId != null) {
      return deviceId;
    }

    final random = Random.secure();

    deviceId = List.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    await _storage.write(
      key: 'device_id',
      value: deviceId,
    );

    return deviceId;
  }

  String _getDeviceType() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';

    throw Exception('Plateforme non prise en charge.');
  }

  String _getDeviceName() {
    if (Platform.isAndroid) return 'Android device';
    if (Platform.isIOS) return 'Apple device';

    return 'Unknown device';
  }

  // ----------------------------------
  // CONNEXION
  // ----------------------------------

  Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final deviceId = await _getDeviceId();

    final response = await ApiService.post(
      Uri.parse('$baseUrl/auth/login'),
      body: {
        'email': email.trim(),
        'password': password,
        'device_id': deviceId,
        'device_name': _getDeviceName(),
        'device_type': _getDeviceType(),
      },
    );
    print('========== LOGIN DEBUG ==========');
    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');
    print('=================================');

    final responseData = _decodeResponse(response);

    _checkExpectedStatus(
      response,
      responseData,
      200,
      'Connexion impossible.',
    );

    final data = Map<String, dynamic>.from(responseData['data']);

    await _saveTokens(data);

    return Map<String, dynamic>.from(data['user']);
  }

  // ----------------------------------
  // STOCKAGE DES TOKENS
  // ----------------------------------

  Future<void> _saveTokens(
    Map<String, dynamic> data,
  ) async {
    final accessToken = data['access_token'];
    final refreshToken = data['refresh_token'];

    if (accessToken is! String || refreshToken is! String) {
      throw ApiException(
        'Les tokens sont absents de la réponse API.',
      );
    }

    await _storage.write(
      key: 'access_token',
      value: accessToken,
    );

    await _storage.write(
      key: 'refresh_token',
      value: refreshToken,
    );
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: 'access_token');
  }

  // ----------------------------------
  // RENOUVELLEMENT DU JWT
  // ----------------------------------

  Future<bool> refreshToken() async {
    final refreshToken = await _storage.read(key: 'refresh_token');

    if (refreshToken == null) {
      return false;
    }

    // Une erreur réseau est propagée.
    // Elle ne doit pas supprimer les tokens de l'utilisateur.
    final response = await ApiService.post(
      Uri.parse('$baseUrl/auth/refresh'),
      body: {
        'refresh_token': refreshToken,
      },
    );

    final responseData = _decodeResponse(response);

    // Si le serveur refuse le refresh token,
    // on déconnecte localement l'utilisateur.
    if (response.statusCode != 200) {
      await logoutLocal();
      return false;
    }

    final data = Map<String, dynamic>.from(responseData['data']);

    await _saveTokens(data);

    return true;
  }

  // ----------------------------------
  // PROFIL UTILISATEUR
  // ----------------------------------

  Future<Map<String, dynamic>> getMe() async {
    String? accessToken = await getAccessToken();

    if (accessToken == null) {
      throw ApiException('Utilisateur non connecté.');
    }

    var response = await ApiService.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    // Renouvellement automatique si le JWT a expiré.
    if (response.statusCode == 401) {
      final refreshed = await refreshToken();

      if (!refreshed) {
        throw ApiException('Session expirée.');
      }

      accessToken = await getAccessToken();

      if (accessToken == null) {
        throw ApiException('Session expirée.');
      }

      response = await ApiService.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );
    }

    final responseData = _decodeResponse(response);

    _checkExpectedStatus(
      response,
      responseData,
      200,
      'Impossible de récupérer le profil.',
    );

    return Map<String, dynamic>.from(responseData['data']);
  }

  // ----------------------------------
  // MODIFICATION DU NOM D'UTILISATEUR
  // ----------------------------------

  Future<Map<String, dynamic>> updateUsername(
    String username,
  ) async {
    final responseData = await _authenticatedPatch(
      '/auth/username',
      {
        'username': username.trim(),
      },
    );

    return Map<String, dynamic>.from(
      responseData['data'],
    );
  }

  // ----------------------------------
  // MODIFICATION DU MOT DE PASSE
  // ----------------------------------

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _authenticatedPatch(
      '/auth/change-password',
      {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  // ----------------------------------
  // REQUÊTE PATCH AUTHENTIFIÉE
  // ----------------------------------

  Future<Map<String, dynamic>> _authenticatedPatch(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    String? accessToken = await getAccessToken();

    if (accessToken == null) {
      throw ApiException('Utilisateur non connecté.');
    }

    Future<http.Response> sendRequest(String token) {
      return ApiService.patch(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Authorization': 'Bearer $token',
        },
        body: body,
      );
    }

    var response = await sendRequest(accessToken);

    // Renouvellement automatique si le JWT a expiré.
    if (response.statusCode == 401) {
      final refreshed = await refreshToken();

      if (!refreshed) {
        throw ApiException('Session expirée.');
      }

      accessToken = await getAccessToken();

      if (accessToken == null) {
        throw ApiException('Session expirée.');
      }

      response = await sendRequest(accessToken);
    }

    final responseData = _decodeResponse(response);

    _checkExpectedStatus(
      response,
      responseData,
      200,
      'Impossible de modifier les informations.',
    );

    return responseData;
  }

  // ----------------------------------
  // DECONNEXION SERVEUR
  // ----------------------------------

  Future<void> logout() async {
    final accessToken = await getAccessToken();

    try {
      if (accessToken != null) {
        final response = await ApiService.post(
           Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        );

        final responseData = _decodeResponse(response);

        _checkExpectedStatus(
          response,
          responseData,
          200,
          'Erreur serveur lors de la déconnexion.',
        );
      }
    } finally {
      // La déconnexion locale reste garantie,
      // même si le serveur est indisponible.
      await logoutLocal();
    }
  }

  // ----------------------------------
  // INSCRIPTION
  // ----------------------------------

  // ----------------------------------
  // INSCRIPTION
  // ----------------------------------

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required bool acceptTerms,
    required String captchaToken,
  }) async {
    final deviceId = await _getDeviceId();

    final response = await ApiService.post(
      Uri.parse('$baseUrl/auth/register'),
      body: {
        'username': username,
        'email': email,
        'password': password,
        'accept_terms': acceptTerms,
        'device_id': deviceId,
        'device_name': _getDeviceName(),
        'device_type': _getDeviceType(),

        // Jeton Cloudflare Turnstile
        'turnstile_token': captchaToken,
      },
    );

    print('REGISTER STATUS: ${response.statusCode}');
    print('REGISTER BODY: ${response.body}');

    final responseData = _decodeResponse(response);

    _checkExpectedStatus(
      response,
      responseData,
      201,
      'Inscription impossible.',
    );

    final data = Map<String, dynamic>.from(responseData['data']);

    await _saveTokens(data);

    return Map<String, dynamic>.from(data['user']);
  }
  // ----------------------------------
  // REINITIALISATION DU MOT DE PASSE
  // ----------------------------------
Future<void> resetPassword({
  required String token,
  required String newPassword,
}) async {
  final response = await ApiService.post(
    Uri.parse('$baseUrl/auth/reset-password'),
    body: {
      'token': token,
      'new_password': newPassword,
    },
  );

  print('========== RESET PASSWORD DEBUG ==========');
  print('STATUS: ${response.statusCode}');
  print('BODY: ${response.body}');
  print('TOKEN RECEIVED: ${token.isNotEmpty}');
  print('TOKEN LENGTH: ${token.length}');
  print('===========================================');

  final responseData = _decodeResponse(response);

  _checkExpectedStatus(
    response,
    responseData,
    200,
    'Impossible de réinitialiser le mot de passe.',
  );
}
  // ----------------------------------
  // MOT DE PASSE OUBLIE
  // ----------------------------------

Future<void> forgotPassword({
  required String email,
  required String captchaToken,
}) async {
  final response = await ApiService.post(
    Uri.parse('$baseUrl/auth/forgot-password'),
    body: {
      'email': email.trim(),
      'turnstile_token': captchaToken,
    },
  );

  print('========== FORGOT PASSWORD DEBUG ==========');
  print('STATUS: ${response.statusCode}');
  print('BODY: ${response.body}');
  print('===========================================');

  final responseData = _decodeResponse(response);

  _checkExpectedStatus(
    response,
    responseData,
    200,
    'Impossible d’envoyer le lien de réinitialisation.',
  );
}

  // ----------------------------------
  // SUPPRESSION LOCALE DES TOKENS
  // ----------------------------------

  Future<void> logoutLocal() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  // ----------------------------------
  // TEST NEWS
  // ----------------------------------

  Future<void> testNews() async {
    try {
      final uri = Uri.parse('$baseUrl/news');

      print('NEWS URL: $uri');

     final response = await ApiService.get(uri);

      print('NEWS STATUS: ${response.statusCode}');
      print('NEWS BODY: ${response.body}');
    } catch (e, stackTrace) {
      print('NEWS ERROR: ${ApiService.userMessage(e)}');
      print(stackTrace);
    }
  }

  // ----------------------------------
  // DECODAGE DES REPONSES
  // ----------------------------------

  Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Réponse non JSON.
    }

    throw ApiException(
      'Réponse invalide du serveur.',
      statusCode: response.statusCode,
    );
  }

  // ----------------------------------
  // VERIFICATION DU CODE HTTP
  // ----------------------------------

  void _checkExpectedStatus(
    http.Response response,
    Map<String, dynamic> responseData,
    int expectedStatus,
    String fallbackMessage,
  ) {
    if (response.statusCode == expectedStatus) {
      return;
    }

    final apiMessage = responseData['message'];

    if (apiMessage is String && apiMessage.trim().isNotEmpty) {
      throw ApiException(
        apiMessage,
        statusCode: response.statusCode,
      );
    }

    ApiService.checkResponse(
      response    );

    throw ApiException(
      fallbackMessage,
      statusCode: response.statusCode,
    );
  }
}
