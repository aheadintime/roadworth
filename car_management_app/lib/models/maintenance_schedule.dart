class MaintenanceSchedule {
  const MaintenanceSchedule({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.note,
    required this.dueDate,
    required this.dueOdometer,
    required this.recurrenceDays,
    required this.recurrenceOdometer,
    required this.isActive,
    required this.completedAt,
  });

  final String id;
  final String vehicleId;
  final String category;
  final String note;
  final DateTime? dueDate;
  final int? dueOdometer;
  final int? recurrenceDays;
  final int? recurrenceOdometer;
  final bool isActive;
  final DateTime? completedAt;

  bool get isRecurring => recurrenceDays != null || recurrenceOdometer != null;

  bool isDue({required DateTime now, required int currentOdometer}) {
    if (!isActive) {
      return false;
    }

    return (dueDate != null && !dueDate!.isAfter(now)) ||
        (dueOdometer != null && dueOdometer! <= currentOdometer);
  }
}
