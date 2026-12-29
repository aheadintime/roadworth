import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/src/repositories/impl/inmemory/in_memory_base_repository.dart';
import 'package:car_management_repository/src/repositories/maintenance_history_repository.dart';
import 'package:car_management_repository/src/repositories/maintenance_schedule_repository.dart';

class InMemoryMaintenanceScheduleRepository
    extends InMemoryBaseRepositoryForVehicle<MaintenanceScheduleDto, String>
    implements MaintenanceScheduleRepository {
  InMemoryMaintenanceScheduleRepository(this._historyRepository)
    : super(
        idSelector: (item) => item.id,
        vehicleIdSelector: (item) => item.vehicleId,
      );

  final MaintenanceHistoryRepository _historyRepository;

  @override
  Future<void> complete({
    required String scheduleId,
    required DateTime completedAt,
    required int odometerValue,
    required double cost,
    required String currency,
    required String note,
  }) async {
    final schedule = await getById(scheduleId);
    if (schedule == null) {
      throw StateError('No maintenance schedule exists with ID $scheduleId.');
    }

    if (schedule.scheduleType == 'maintenance') {
      await _historyRepository.create(
        MaintenanceHistoryItemDto(
          id: completedAt.microsecondsSinceEpoch.toString(),
          vehicleId: schedule.vehicleId,
          date: completedAt,
          note: note,
          category: schedule.category,
          cost: cost,
          currency: currency,
        ),
      );
    }

    final hasRecurrence =
        schedule.recurrenceDays != null ||
        schedule.recurrenceMonths != null ||
        schedule.recurrenceOdometer != null;
    await update(
      scheduleId,
      schedule.copyWith(
        dueDate: schedule.recurrenceMonths != null
            ? _addMonths(completedAt, schedule.recurrenceMonths!)
            : schedule.recurrenceDays == null
            ? null
            : completedAt.add(Duration(days: schedule.recurrenceDays!)),
        dueOdometer: schedule.recurrenceOdometer == null
            ? null
            : odometerValue + schedule.recurrenceOdometer!,
        isActive: hasRecurrence,
        completedAt: completedAt,
      ),
    );
  }
}

DateTime _addMonths(DateTime date, int months) {
  final monthIndex = date.month - 1 + months;
  final year = date.year + monthIndex ~/ 12;
  final month = monthIndex % 12 + 1;
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final day = date.day < daysInMonth ? date.day : daysInMonth;
  return date.isUtc
      ? DateTime.utc(
          year,
          month,
          day,
          date.hour,
          date.minute,
          date.second,
          date.millisecond,
          date.microsecond,
        )
      : DateTime(
          year,
          month,
          day,
          date.hour,
          date.minute,
          date.second,
          date.millisecond,
          date.microsecond,
        );
}
