
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  debugPrint('FCM BACKGROUND: ${message.messageId}');
  debugPrint('FCM DATA: ${message.data}');
}

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static const String _preferenceKey = 'notifications_enabled';

  static bool _isEnabled = false;

  static bool get isEnabled => _isEnabled;

  static bool _listenersInitialized = false;

  // ----------------------------------
  // INITIALISATION
  // ----------------------------------

  /// Initialise les préférences et les écouteurs FCM.
  /// Ne demande jamais automatiquement l'autorisation.
  static Future<void> initialize() async {
    _initializeListeners();

    final enabled = await refreshStatus();

    if (enabled) {
      final token = await _messaging.getToken();
      debugPrint('FCM TOKEN: $token');
    }
  }

  // ----------------------------------
  // ACTUALISATION DU STATUT
  // ----------------------------------

  /// Vérifie que les notifications sont toujours autorisées
  /// par le téléphone et activées dans les préférences.
  static Future<bool> refreshStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final savedPreference =
        prefs.getBool(_preferenceKey) ?? false;

    if (!savedPreference) {
      _isEnabled = false;
      return false;
    }

    final settings = await _messaging.getNotificationSettings();

    final authorized =
        settings.authorizationStatus ==
            AuthorizationStatus.authorized ||
        settings.authorizationStatus ==
            AuthorizationStatus.provisional;

    if (!authorized) {
      _isEnabled = false;
      await prefs.setBool(_preferenceKey, false);

      debugPrint('FCM: Autorisation retirée ou indisponible');

      return false;
    }

    _isEnabled = true;

    debugPrint('FCM: Notifications autorisées');

    return true;
  }

  // ----------------------------------
  // ECOUTEURS FCM
  // ----------------------------------

  static void _initializeListeners() {
    if (_listenersInitialized) return;

    _listenersInitialized = true;

    _messaging.onTokenRefresh.listen((newToken) {
      if (!_isEnabled) return;

      debugPrint('FCM NEW TOKEN: $newToken');

      // Enregistrement backend à ajouter.
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (!_isEnabled) return;

      debugPrint(
        'FCM FOREGROUND: ${message.notification?.title}',
      );

      debugPrint(
        'FCM BODY: ${message.notification?.body}',
      );

      debugPrint('FCM DATA: ${message.data}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        if (!_isEnabled) return;

        debugPrint('FCM NOTIFICATION OPENED');
        debugPrint('FCM DATA: ${message.data}');
      },
    );

    _messaging.getInitialMessage().then((message) {
      if (message != null && _isEnabled) {
        debugPrint('FCM APP OPENED FROM TERMINATED STATE');
        debugPrint('FCM DATA: ${message.data}');
      }
    });
  }

  // ----------------------------------
  // ACTIVATION / DESACTIVATION
  // ----------------------------------

  static Future<bool> setNotificationsEnabled(
    bool enabled,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    if (enabled) {
      // Demande l'autorisation uniquement après
      // l'action de l'utilisateur dans les paramètres.

      final authorized = await _requestPermission();

      if (!authorized) {
        _isEnabled = false;

        await prefs.setBool(_preferenceKey, false);

        debugPrint('FCM: Autorisation refusée');

        return false;
      }

      _isEnabled = true;

      await prefs.setBool(_preferenceKey, true);

      _initializeListeners();

      final token = await _messaging.getToken();

      debugPrint('FCM TOKEN: $token');

      // Enregistrement backend à ajouter.

      return true;
    }

    // Désactivation.

    _isEnabled = false;

    await prefs.setBool(_preferenceKey, false);

    await _messaging.deleteToken();

    debugPrint('FCM: Notifications désactivées');

    // Désactivation backend à ajouter.

    return true;
  }

  // ----------------------------------
  // AUTORISATION SYSTEME
  // ----------------------------------

  static Future<bool> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'FCM PERMISSION: ${settings.authorizationStatus}',
    );

    return settings.authorizationStatus ==
            AuthorizationStatus.authorized ||
        settings.authorizationStatus ==
            AuthorizationStatus.provisional;
  }
}
