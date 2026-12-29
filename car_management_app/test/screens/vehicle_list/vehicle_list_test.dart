import 'package:car_management_repository/car_management_repository.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/screens/vehicle_list/vehicle_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adds fuel logs from the vehicle detail fuel tab', (
    tester,
  ) async {
    final vehicleRepository = InMemoryVehicleRepository();
    final fuelLogRepository = InMemoryFuelLogRepository();
    final maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    final odometerLogRepository = InMemoryOdometerLogRepository();
    await vehicleRepository.create(
      const VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2022,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Comet',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultCurrencyProvider.overrideWith(
            _TestDefaultCurrencyNotifier.new,
          ),
          vehicleRepositoryProvider.overrideWithValue(vehicleRepository),
          fuelLogRepositoryProvider.overrideWithValue(fuelLogRepository),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            maintenanceHistoryRepository,
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            odometerLogRepository,
          ),
          notificationRepositoryProvider.overrideWithValue(
            InMemoryNotificationRepository(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VehicleListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fuel logs'));
    await tester.pumpAndSettle();

    expect(find.text('No fuel logs yet'), findsOneWidget);
    await tester.tap(find.text('Add fuel log'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('fuel-log-odometer')),
      '12500',
    );
    await tester.enterText(
      find.byKey(const ValueKey('fuel-log-litres')),
      '35,5',
    );
    await tester.enterText(
      find.byKey(const ValueKey('fuel-log-cost')),
      '52,75',
    );
    await tester.tap(find.byKey(const ValueKey('fuel-log-currency')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EUR').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save fuel log'));
    await tester.pumpAndSettle();

    final savedLogs = await fuelLogRepository.getByVehicleId('vehicle-1');
    expect(savedLogs, hasLength(1));
    expect(savedLogs.single.currentOdometerValue, 12500);
    expect(savedLogs.single.currency, 'EUR');
    expect(savedLogs.single.totalCost, 52.75);
    expect(find.textContaining('35.5 L'), findsOneWidget);
  });

  testWidgets('creates a vehicle from the bottom sheet', (tester) async {
    final repository = InMemoryVehicleRepository();
    await repository.delete('test');
    final fuelLogRepository = InMemoryFuelLogRepository();
    final maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    final odometerLogRepository = InMemoryOdometerLogRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(repository),
          fuelLogRepositoryProvider.overrideWithValue(fuelLogRepository),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            maintenanceHistoryRepository,
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            odometerLogRepository,
          ),
          notificationRepositoryProvider.overrideWithValue(
            InMemoryNotificationRepository(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VehicleListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add vehicle'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('vehicle-make')), 'Honda');
    await tester.enterText(
      find.byKey(const ValueKey('vehicle-model')),
      'Civic',
    );
    await tester.enterText(find.byKey(const ValueKey('vehicle-year')), '2022');
    await tester.enterText(
      find.byKey(const ValueKey('vehicle-plate')),
      'ABC123',
    );
    await tester.enterText(find.byKey(const ValueKey('vehicle-vin')), 'VIN123');
    await tester.enterText(
      find.byKey(const ValueKey('vehicle-odometer')),
      '12000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('vehicle-nickname')),
      'Comet',
    );
    await tester.tap(find.text('Save vehicle'));
    await tester.pumpAndSettle();

    expect(await repository.getAll(), hasLength(1));
    expect(find.text('Comet'), findsOneWidget);
  });

  testWidgets('shows vehicles from the vehicle list provider', (tester) async {
    final repository = InMemoryVehicleRepository();
    final fuelLogRepository = InMemoryFuelLogRepository();
    final maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    final odometerLogRepository = InMemoryOdometerLogRepository();
    await repository.create(
      const VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2022,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Comet',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(repository),
          fuelLogRepositoryProvider.overrideWithValue(fuelLogRepository),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            maintenanceHistoryRepository,
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            odometerLogRepository,
          ),
          notificationRepositoryProvider.overrideWithValue(
            InMemoryNotificationRepository(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VehicleListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comet'), findsOneWidget);
    expect(
      find.text('2022 · ABC123\nStarting odometer: 12000'),
      findsOneWidget,
    );

    await tester.tap(find.text('Comet'));
    await tester.pumpAndSettle();

    expect(find.text('Vehicle details'), findsNothing);
    expect(find.text('Comet'), findsOneWidget);
    expect(find.text('VIN123'), findsOneWidget);
    await tester.tap(find.text('Fuel logs'));
    await tester.pumpAndSettle();

    expect(find.text('No fuel logs yet'), findsOneWidget);
  });

  testWidgets('opens notifications and updates the unread badge', (
    tester,
  ) async {
    final vehicleRepository = InMemoryVehicleRepository();
    final fuelLogRepository = InMemoryFuelLogRepository();
    final maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    final odometerLogRepository = InMemoryOdometerLogRepository();
    final notificationRepository = InMemoryNotificationRepository([
      NotificationDeliveryDto(
        id: 'notification-1',
        vehicleId: 'vehicle-1',
        vehicleName: 'Comet',
        kind: NotificationKind.odometerInactive,
        sentAt: DateTime.utc(2026, 12, 29),
        readAt: null,
      ),
    ]);
    await vehicleRepository.create(
      const VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2022,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Comet',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(vehicleRepository),
          fuelLogRepositoryProvider.overrideWithValue(fuelLogRepository),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            maintenanceHistoryRepository,
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            odometerLogRepository,
          ),
          notificationRepositoryProvider.overrideWithValue(
            notificationRepository,
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VehicleListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Update your odometer'), findsOneWidget);
    expect(
      find.textContaining('Comet has not had a mileage update in over a week.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Update your odometer'));
    await tester.pumpAndSettle();

    expect(find.text('Fuel logs'), findsOneWidget);
    expect(await notificationRepository.getUnreadCount(), 0);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  testWidgets('uses a navigation rail on wide screens', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vehicleRepository = InMemoryVehicleRepository();
    await vehicleRepository.create(
      const VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2022,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Comet',
      ),
    );
    final maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(vehicleRepository),
          fuelLogRepositoryProvider.overrideWithValue(
            InMemoryFuelLogRepository(),
          ),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            maintenanceHistoryRepository,
          ),
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            InMemoryMaintenanceScheduleRepository(maintenanceHistoryRepository),
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            InMemoryOdometerLogRepository(),
          ),
          notificationRepositoryProvider.overrideWithValue(
            InMemoryNotificationRepository(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VehicleListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('main-navigation-rail')), findsOneWidget);
    expect(find.byKey(const ValueKey('main-navigation-bar')), findsNothing);
    await tester.tap(find.byIcon(Icons.event_note_outlined));
    await tester.pumpAndSettle();

    expect(find.text('No schedules yet'), findsOneWidget);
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
