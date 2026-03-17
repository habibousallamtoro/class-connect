// lib/features/notifications/data/notifications_store.dart

import 'package:flutter/foundation.dart';
import 'package:class_connect/features/notifications/data/mock_notifications.dart';
import 'package:class_connect/features/notifications/domain/notification_item.dart';

class NotificationsStore {
  NotificationsStore._();
  static final NotificationsStore instance = NotificationsStore._();

  final ValueNotifier<List<NotificationItem>> items =
      ValueNotifier<List<NotificationItem>>(List<NotificationItem>.from(mockNotifications));

  void markAllRead() {
    items.value = items.value.map((n) => n.copyWith(isRead: true)).toList();
  }

  void toggleRead(String id) {
    items.value = items.value.map((n) {
      if (n.id != id) return n;
      return n.copyWith(isRead: !n.isRead);
    }).toList();
  }

  void add(NotificationItem n) {
    items.value = [n, ...items.value];
  }

  void clear() {
    items.value = const <NotificationItem>[];
  }
}