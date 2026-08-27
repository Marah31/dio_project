import 'dart:async';
import 'package:dio_project/core/router/app_router.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;

  void dispose() {
    _foregroundSubscription?.cancel();
    _openedAppSubscription?.cancel();
    _foregroundSubscription = null;
    _openedAppSubscription = null;
    debugPrint('Notification listeners cancelled successfully.');
  }

  Future<void> initNotifications({
    Function(Map<String, dynamic>)? onNotificationTap,
  }) async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      debugPrint('User declined notification permissions');
      return;
    }

    _foregroundSubscription = FirebaseMessaging.onMessage.listen((
      RemoteMessage message,
    ) {
      final notification = message.notification;
        if (notification != null) {
        scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title ?? 'Notification',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (notification.body != null) Text(notification.body!),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });

    _openedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen((
      RemoteMessage message,
    ) {
      debugPrint(
        'Notification clicked while app was in background: ${message.data}',
      );
      if (onNotificationTap != null) {
        onNotificationTap(message.data);
      }
    });

    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        'App launched from terminated state via notification: ${initialMessage.data}',
      );
      if (onNotificationTap != null) {
        onNotificationTap(initialMessage.data);
      }
    }
  }
}
