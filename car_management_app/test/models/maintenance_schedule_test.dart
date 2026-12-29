import 'package:car_management_app/models/maintenance_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 28, 12);

  test('a schedule is due when either configured threshold is reached', () {
    final dueByDate = _schedule(dueDate: now);
    final dueByOdometer = _schedule(dueOdometer: 20000);
    final upcoming = _schedule(
      dueDate: now.add(const Duration(days: 1)),
      dueOdometer: 20000,
    );

    expect(dueByDate.isDue(now: now, currentOdometer: 15000), isTrue);
    expect(dueByOdometer.isDue(now: now, currentOdometer: 20000), isTrue);
    expect(upcoming.isDue(now: now, currentOdometer: 19999), isFalse);
  });

  test('a completed one-time schedule is not due', () {
    final schedule = _schedule(
      dueDate: now.subtract(const Duration(days: 1)),
      isActive: false,
    );

    expect(schedule.isDue(now: now, currentOdometer: 25000), isFalse);
  });
}

MaintenanceSchedule _schedule({
  DateTime? dueDate,
  int? dueOdometer,
  bool isActive = true,
}) => MaintenanceSchedule(
  id: 'schedule-1',
  vehicleId: 'vehicle-1',
  category: 'Oil change',
  note: '',
  dueDate: dueDate,
  dueOdometer: dueOdometer,
  recurrenceDays: null,
  recurrenceOdometer: null,
  isActive: isActive,
  completedAt: null,
);
