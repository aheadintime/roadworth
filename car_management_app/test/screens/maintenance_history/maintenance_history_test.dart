import 'package:car_management_repository/car_management_repository.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/screens/maintenance_history/maintenance_history.dart';
import 'package:car_management_app/screens/maintenance_history_detail/maintenance_history_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  testWidgets('shows existing maintenance records', (tester) async {
    final repository = InMemoryMaintenanceHistoryRepository();
    await repository.create(
      MaintenanceHistoryItemDto(
        id: 'maintenance-1',
        vehicleId: 'vehicle-1',
        date: DateTime(2024, 1, 2),
        category: 'Service',
        note: 'Oil change',
        cost: 80,
        currency: 'USD',
        attachmentReferences: ['/receipts/oil-change.pdf'],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultCurrencyProvider.overrideWith(
            _TestDefaultCurrencyNotifier.new,
          ),
          maintenanceHistoryRepositoryProvider.overrideWithValue(repository),
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            InMemoryMaintenanceScheduleRepository(
              InMemoryMaintenanceHistoryRepository(),
            ),
          ),
        ],
        child: const LocalizedTestApp(
          home: Scaffold(body: MaintenanceHistoryTab(vehicleId: 'vehicle-1')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service'), findsOneWidget);
    expect(find.textContaining('Oil change'), findsOneWidget);

    await tester.tap(find.text('Service'));
    await tester.pumpAndSettle();

    expect(find.byType(MaintenanceHistoryDetailScreen), findsOneWidget);
    expect(find.text('Attachments'), findsOneWidget);
    expect(find.text('oil-change.pdf'), findsOneWidget);
    expect(find.text('/receipts/oil-change.pdf'), findsOneWidget);
  });

  testWidgets('creates a maintenance record from the bottom sheet', (
    tester,
  ) async {
    final repository = InMemoryMaintenanceHistoryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultCurrencyProvider.overrideWith(
            _TestDefaultCurrencyNotifier.new,
          ),
          maintenanceHistoryRepositoryProvider.overrideWithValue(repository),
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            InMemoryMaintenanceScheduleRepository(
              InMemoryMaintenanceHistoryRepository(),
            ),
          ),
        ],
        child: const LocalizedTestApp(
          home: Scaffold(body: MaintenanceHistoryTab(vehicleId: 'vehicle-1')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add maintenance record'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('maintenance-category')),
      'Service',
    );
    await tester.enterText(
      find.byKey(const ValueKey('maintenance-note')),
      'Oil change',
    );
    await tester.enterText(
      find.byKey(const ValueKey('maintenance-cost')),
      '120.50',
    );
    await tester.tap(find.byKey(const ValueKey('maintenance-currency')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GBP').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save maintenance record'));
    await tester.pumpAndSettle();

    final records = await repository.getByVehicleId('vehicle-1');
    final savedAt = DateTime.now();
    expect(records, hasLength(1));
    expect(records.single.category, 'Service');
    expect(records.single.note, 'Oil change');
    expect(records.single.date.year, savedAt.year);
    expect(records.single.date.month, savedAt.month);
    expect(records.single.date.day, savedAt.day);
    expect(records.single.cost, 120.5);
    expect(records.single.currency, 'GBP');
    expect(find.text('Add maintenance record'), findsOneWidget);
  });

  testWidgets('creates a recurring odometer-based maintenance schedule', (
    tester,
  ) async {
    final historyRepository = InMemoryMaintenanceHistoryRepository();
    final scheduleRepository = InMemoryMaintenanceScheduleRepository(
      historyRepository,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            historyRepository,
          ),
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            scheduleRepository,
          ),
          vehicleDetailProvider('vehicle-1').overrideWith(
            (ref) async => const Vehicle(
              id: 'vehicle-1',
              make: 'Honda',
              model: 'Civic',
              year: 2020,
              plate: 'ABC123',
              vin: 'VIN123',
              startingOdometer: 15000,
              nickname: 'Daily',
            ),
          ),
        ],
        child: const LocalizedTestApp(
          home: Scaffold(body: MaintenanceHistoryTab(vehicleId: 'vehicle-1')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schedule maintenance'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('maintenance-schedule-category')),
      'Oil change',
    );
    await tester.enterText(
      find.byKey(const ValueKey('maintenance-schedule-odometer')),
      '20000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('maintenance-schedule-repeat-odometer')),
      '5000',
    );
    await tester.ensureVisible(find.text('Save schedule'));
    await tester.tap(find.text('Save schedule'));
    await tester.pumpAndSettle();

    final schedules = await scheduleRepository.getByVehicleId('vehicle-1');
    expect(schedules, hasLength(1));
    expect(schedules.single.category, 'Oil change');
    expect(schedules.single.dueOdometer, 20000);
    expect(schedules.single.recurrenceOdometer, 5000);
    expect(find.text('Oil change'), findsOneWidget);
  });
}

class _TestDefaultCurrencyNotifier extends DefaultCurrencyNotifier {
  @override
  String build() => 'USD';

  @override
  Future<void> setDefaultCurrency(String currency) async {
    state = currency.trim().toUpperCase();
  }
}
