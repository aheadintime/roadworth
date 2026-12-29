import 'package:car_management_data/car_management_data.dart';

abstract interface class NotificationRepository {
  Future<List<NotificationDeliveryDto>> getSentNotifications();

  Future<int> getUnreadCount();

  Future<void> markAsRead(String notificationId);
}
