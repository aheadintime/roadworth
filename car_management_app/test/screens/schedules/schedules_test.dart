import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/schedules/schedules.dart';
import 'package:car_management_app/screens/vehicle_list/vehicle_list.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  const vehicle = Vehicle(
    id: 'vehicle-1',
    make: 'Honda',
    model: 'Civic',
    year: 2022,
    plate: 'ABC123',
    vin: 'VIN123',
    startingOdometer: 12000,
    nickname: 'Comet',
  );

  testWidgets('creates a vehicle-tax reminder with annual recurrence', (
    tester,
  ) async {
    final historyRepository = InMemoryMaintenanceHistoryRepository();
    final scheduleRepository = InMemoryMaintenanceScheduleRepository(
      historyRepository,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleListProvider.overrideWith((ref) async => [vehicle]),
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            scheduleRepository,
          ),
        ],
        child: const LocalizedTestApp(home: SchedulesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add schedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('schedule-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vehicle tax').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('schedule-category')),
      'Annual road tax',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('schedule-date')));
    await tester.tap(find.byKey(const ValueKey('schedule-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save schedule'));
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();

    final schedules = await scheduleRepository.getAll();
    expect(schedules, hasLength(1));
    expect(schedules.single.vehicleId, 'vehicle-1');
    expect(schedules.single.scheduleType, 'vehicle_tax');
    expect(schedules.single.category, 'Annual road tax');
    expect(schedules.single.dueDate, isNotNull);
    expect(schedules.single.recurrenceMonths, 12);
  });

  testWidgets('opens schedules from the main navigation bar', (tester) async {
    final scheduleRepository = InMemoryMaintenanceScheduleRepository(
      InMemoryMaintenanceHistoryRepository(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleListProvider.overrideWith((ref) async => [vehicle]),
          unreadNotificationCountProvider.overrideWith((ref) async => 0),
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            scheduleRepository,
          ),
        ],
        child: const LocalizedTestApp(home: VehicleListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schedules'));
    await tester.pumpAndSettle();

    expect(find.byType(SchedulesScreen), findsOneWidget);
    expect(find.text('No schedules yet'), findsOneWidget);
  });
}
