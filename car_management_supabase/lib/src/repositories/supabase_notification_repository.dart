import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseNotificationRepository implements NotificationRepository {
  const SupabaseNotificationRepository(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<List<NotificationDeliveryDto>> getSentNotifications() async {
    final rows = await _supabase
        .from('notification_deliveries')
        .select(
          'id,vehicle_id,notification_type,sent_at,read_at,'
          'vehicle:vehicles!notification_deliveries_vehicle_owner_fkey('
          'nickname,make,model),'
          'schedule:maintenance_schedules!notification_deliveries_schedule_id_fkey('
          'category)',
        )
        .eq('status', 'sent')
        .order('sent_at', ascending: false);
    return List.unmodifiable(rows.map(_decode));
  }

  @override
  Future<int> getUnreadCount() async {
    final rows = await _supabase
        .from('notification_deliveries')
        .select('id')
        .eq('status', 'sent')
        .isFilter('read_at', null);
    return rows.length;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _supabase
        .from('notification_deliveries')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', notificationId)
        .isFilter('read_at', null);
  }

  static NotificationDeliveryDto _decode(Map<String, dynamic> row) {
    final vehicle = row['vehicle'] as Map<String, dynamic>?;
    if (vehicle == null) {
      throw const FormatException(
        'Notification delivery is missing its vehicle.',
      );
    }

    final nickname = (vehicle['nickname'] as String).trim();
    final vehicleName = nickname.isNotEmpty
        ? nickname
        : '${vehicle['make'] as String} ${vehicle['model'] as String}';
    final schedule = row['schedule'] as Map<String, dynamic>?;
    final sentAt = row['sent_at'] as String?;
    if (sentAt == null) {
      throw const FormatException(
        'Sent notification is missing its sent timestamp.',
      );
    }

    return NotificationDeliveryDto(
      id: row['id'] as String,
      vehicleId: row['vehicle_id'] as String,
      vehicleName: vehicleName,
      kind: NotificationKind.fromDatabaseValue(
        row['notification_type'] as String,
      ),
      sentAt: DateTime.parse(sentAt),
      readAt: row['read_at'] == null
          ? null
          : DateTime.parse(row['read_at'] as String),
      maintenanceCategory: schedule?['category'] as String?,
    );
  }
}
