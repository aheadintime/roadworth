enum NotificationKind {
  maintenanceDue('maintenance_due'),
  odometerInactive('odometer_inactive');

  const NotificationKind(this.databaseValue);

  final String databaseValue;

  static NotificationKind fromDatabaseValue(String value) => switch (value) {
    'maintenance_due' => NotificationKind.maintenanceDue,
    'odometer_inactive' => NotificationKind.odometerInactive,
    _ => throw FormatException('Unknown notification type: $value'),
  };
}

class NotificationDeliveryDto {
  const NotificationDeliveryDto({
    required this.id,
    required this.vehicleId,
    required this.vehicleName,
    required this.kind,
    required this.sentAt,
    required this.readAt,
    this.maintenanceCategory,
  });

  final String id;
  final String vehicleId;
  final String vehicleName;
  final NotificationKind kind;
  final DateTime sentAt;
  final DateTime? readAt;
  final String? maintenanceCategory;

  bool get isUnread => readAt == null;

  NotificationDeliveryDto markRead(DateTime readAt) => NotificationDeliveryDto(
    id: id,
    vehicleId: vehicleId,
    vehicleName: vehicleName,
    kind: kind,
    sentAt: sentAt,
    readAt: readAt,
    maintenanceCategory: maintenanceCategory,
  );
}
