
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(
    this.message, {
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiService {
  static const Duration timeout = Duration(seconds: 20);

  static Future<http.Response> get(
    Uri uri, {
    Map<String, String>? headers,
  }) {
    return _send('GET', uri, headers: headers);
  }

  static Future<http.Response> post(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      'POST',
      uri,
      headers: headers,
      body: body,
    );
  }

  static Future<http.Response> put(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      'PUT',
      uri,
      headers: headers,
      body: body,
    );
  }

  static Future<http.Response> patch(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      'PATCH',
      uri,
      headers: headers,
      body: body,
    );
  }

  static Future<http.Response> delete(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _send(
      'DELETE',
      uri,
      headers: headers,
      body: body,
    );
  }

  static Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) async {
    final client = http.Client();

    try {
      final request = http.Request(method, uri);

      if (headers != null) {
        request.headers.addAll(headers);
      }

      if (body != null) {
        if (body is String) {
            request.body = body;
          } else {
            request.body = jsonEncode(body);

    // Forcer explicitement le format JSON
            request.headers['Content-Type'] =
        'application/json; charset=utf-8';
            }
}

      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);

      return response;
    } on TimeoutException {
      throw const ApiException(
        'Le délai d’attente est dépassé. Vérifie ta connexion et réessaie.',
      );
    } on HandshakeException {
      throw const ApiException(
        'Impossible d’établir une connexion sécurisée au serveur.',
      );
    } on SocketException {
      throw const ApiException(
        'Aucune connexion Internet. Vérifie ta connexion et réessaie.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Impossible de contacter le serveur. Vérifie ta connexion Internet.',
      );
    } on IOException {
      throw const ApiException(
        'Une erreur réseau est survenue. Vérifie ta connexion.',
      );
    } finally {
      client.close();
    }
  }
static void checkResponse(http.Response response) {
  if (response.statusCode >= 200 &&
      response.statusCode < 300) {
    return;
  }

  if (response.statusCode >= 500) {
    throw ApiException(
      'Le serveur est temporairement indisponible. Réessaie plus tard.',
      statusCode: response.statusCode,
    );
  }

  switch (response.statusCode) {
    case 401:
      throw ApiException(
        'Ta session a expiré. Veuillez vous reconnecter.',
        statusCode: 401,
      );

    case 403:
      throw ApiException(
        'Tu n’as pas l’autorisation d’effectuer cette action.',
        statusCode: 403,
      );

    case 404:
      throw ApiException(
        'La ressource demandée est introuvable.',
        statusCode: 404,
      );

    default:
      throw ApiException(
        'Une erreur est survenue. Réessaie.',
        statusCode: response.statusCode,
      );
  }
}

  static String userMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    if (error is FormatException) {
      return 'Les données reçues du serveur sont incorrectes.';
    }

    return 'Une erreur inattendue est survenue.';
  }
}
