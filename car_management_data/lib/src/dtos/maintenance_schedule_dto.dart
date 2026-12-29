import 'package:dart_mappable/dart_mappable.dart';

part 'maintenance_schedule_dto.mapper.dart';

@MappableClass()
class MaintenanceScheduleDto with MaintenanceScheduleDtoMappable {
  const MaintenanceScheduleDto({
    required this.id,
    required this.vehicleId,
    this.scheduleType = 'maintenance',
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
  final String scheduleType;
  final String category;
  final String note;
  final DateTime? dueDate;
  final int? dueOdometer;
  final int? recurrenceDays;
  final int? recurrenceMonths;
  final int? recurrenceOdometer;
  final bool isActive;
  final DateTime? completedAt;
}
