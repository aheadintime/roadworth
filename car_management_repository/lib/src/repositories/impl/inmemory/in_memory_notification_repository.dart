import 'package:car_management_data/car_management_data.dart';

import '../../notification_repository.dart';

class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository([
    Iterable<NotificationDeliveryDto> notifications = const [],
  ]) : _notifications = List.of(notifications);

  final List<NotificationDeliveryDto> _notifications;

  @override
  Future<List<NotificationDeliveryDto>> getSentNotifications() async {
    final notifications = _notifications.toList()
      ..sort((first, second) => second.sentAt.compareTo(first.sentAt));
    return List.unmodifiable(notifications);
  }

  @override
  Future<int> getUnreadCount() async =>
      _notifications.where((notification) => notification.isUnread).length;

  @override
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere(
      (notification) => notification.id == notificationId,
    );
    if (index < 0) {
      throw StateError('No notification exists with ID $notificationId.');
    }

    final notification = _notifications[index];
    if (notification.isUnread) {
      _notifications[index] = notification.markRead(DateTime.now().toUtc());
    }
  }
}
