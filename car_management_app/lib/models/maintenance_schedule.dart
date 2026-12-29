enum ScheduleType {
  maintenance('maintenance'),
  vehicleTax('vehicle_tax'),
  insurance('insurance'),
  custom('custom');

  const ScheduleType(this.value);

  final String value;

  static ScheduleType fromValue(String value) =>
      ScheduleType.values.firstWhere((type) => type.value == value);
}

class MaintenanceSchedule {
  const MaintenanceSchedule({
    required this.id,
    required this.vehicleId,
    this.scheduleType = ScheduleType.maintenance,
    required this.category,
    required this.note,
    required this.dueDate,
    required this.dueOdometer,
    required this.recurrenceDays,
    this.recurrenceMonths,
    required this.recurrenceOdometer,
    required this.isActive,
    required this.completedAt,
  });

  final String id;
  final String vehicleId;
  final ScheduleType scheduleType;
  final String category;
  final String note;
  final DateTime? dueDate;
  final int? dueOdometer;
  final int? recurrenceDays;
  final int? recurrenceMonths;
  final int? recurrenceOdometer;
  final bool isActive;
  final DateTime? completedAt;

  bool get isRecurring =>
      recurrenceDays != null ||
      recurrenceMonths != null ||
      recurrenceOdometer != null;

  bool isDue({required DateTime now, required int currentOdometer}) {
    if (!isActive) {
      return false;
    }

    return (dueDate != null && !dueDate!.isAfter(now)) ||
        (dueOdometer != null && dueOdometer! <= currentOdometer);
  }
}
