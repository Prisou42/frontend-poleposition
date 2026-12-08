
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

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

  static Future<void> initialize() async {
    // Autorisation des notifications
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'FCM PERMISSION: ${settings.authorizationStatus}',
    );

    // Récupération du token FCM
    final token = await _messaging.getToken();

    debugPrint('FCM TOKEN: $token');

    // Écoute des nouveaux tokens
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM NEW TOKEN: $newToken');

      // Enregistrement backend à ajouter ensuite
    });

    // Notifications reçues lorsque l'application est ouverte
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM FOREGROUND: ${message.notification?.title}');
      debugPrint('FCM BODY: ${message.notification?.body}');
      debugPrint('FCM DATA: ${message.data}');
    });

    // Clic sur une notification en arrière-plan
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM NOTIFICATION OPENED');
      debugPrint('FCM DATA: ${message.data}');
    });

    // Clic sur une notification qui a lancé l'application
    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('FCM APP OPENED FROM TERMINATED STATE');
      debugPrint('FCM DATA: ${initialMessage.data}');
    }
  }
}
