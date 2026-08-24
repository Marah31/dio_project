import 'package:dio_project/core/router/app_router.dart';
import 'package:dio_project/services/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  final router = ref.watch(routerProvider);

  service.initNotifications(
    onNotificationTap: (data) {
      if (data.containsKey('productId')) {
        router.go('/product/${data['productId']}');
      } else if (data['target'] == 'profile') {
        router.go('/profile');
      }
    },
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});