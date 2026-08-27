import 'package:dio_project/services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref){
  final service = NotificationService();
  
  Future<void> initNotifications({
    required Function(Map<String, dynamic> data) onNotificationTap,
  }) async {
    await FirebaseMessaging.instance.requestPermission();
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      onNotificationTap(initialMessage.data);
    }
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      onNotificationTap(message.data);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    });
  }

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});