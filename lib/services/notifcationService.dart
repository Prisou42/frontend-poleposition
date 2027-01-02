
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
  static bool _listenersInitialized = false;

  static bool get isEnabled => _isEnabled;

  // ----------------------------------
  // INITIALISATION
  // ----------------------------------

  static Future<void> initialize() async {
    _initializeListeners();
    await refreshStatus();

    if (_isEnabled) {
      final token = await _messaging.getToken();
      debugPrint('FCM TOKEN: $token');
    }
  }

  // ----------------------------------
  // ACTUALISATION DU STATUT
  // ----------------------------------

  static Future<bool> refreshStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final savedPreference =
        prefs.getBool(_preferenceKey) ?? false;

    if (!savedPreference) {
      _isEnabled = false;
      return false;
    }

    final settings =
        await _messaging.getNotificationSettings();

    final authorized =
        settings.authorizationStatus ==
            AuthorizationStatus.authorized ||
        settings.authorizationStatus ==
            AuthorizationStatus.provisional;

    if (!authorized) {
      _isEnabled = false;
      await prefs.setBool(_preferenceKey, false);

      debugPrint('FCM: Notifications non autorisées');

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
      // Vérifier d'abord l'autorisation actuelle.
      var settings =
          await _messaging.getNotificationSettings();

      var authorized =
          settings.authorizationStatus ==
              AuthorizationStatus.authorized ||
          settings.authorizationStatus ==
              AuthorizationStatus.provisional;

      // Demander la permission si elle n'est pas accordée.
      if (!authorized) {
        settings = await _messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        authorized =
            settings.authorizationStatus ==
                AuthorizationStatus.authorized ||
            settings.authorizationStatus ==
                AuthorizationStatus.provisional;
      }

      debugPrint(
        'FCM PERMISSION: ${settings.authorizationStatus}',
      );

      if (!authorized) {
        _isEnabled = false;
        await prefs.setBool(_preferenceKey, false);

        debugPrint('FCM: Permission refusée');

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

    // Désactivation dans PolePosition.
    _isEnabled = false;

    await prefs.setBool(_preferenceKey, false);

    // On conserve le token FCM.
    // La désactivation effective côté serveur devra être
    // gérée par une préférence ou un endpoint backend.

    debugPrint('FCM: Notifications désactivées');

    return true;
  }
}
