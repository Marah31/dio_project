import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;

  void dispose() {
    _foregroundSubscription?.cancel();
    _openedAppSubscription?.cancel();
    debugPrint('Notification listeners cancelled successfully.');
  }

  Future<void> initNotifications() async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      debugPrint('User declined notification permissions');
      return;
    }

    String? token = await _fcm.getToken(
      vapidKey: kIsWeb
          ? const String.fromEnvironment('VAPID_KEY')
          : null,
    );
    debugPrint('FCM Token: $token');

    _foregroundSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground Message Received: ${message.notification?.title}');
    });

    _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notification clicked while app was in background: ${message.data}');
    });

    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App launched from terminated state via notification: ${initialMessage.data}');
    }
  }
}