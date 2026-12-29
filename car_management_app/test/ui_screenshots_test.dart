import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/providers/app_locale_provider.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/maintenance_history_detail/maintenance_history_detail.dart';
import 'package:car_management_app/screens/profile/profile.dart';
import 'package:car_management_app/screens/vehicle_detail/vehicle_detail.dart';
import 'package:car_management_app/screens/vehicle_list/vehicle_list.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';

void main() {
  testWidgets('captures a screenshot for each app section', (tester) async {
    await loadAppFonts();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vehicleRepository = InMemoryVehicleRepository();
    final fuelLogRepository = InMemoryFuelLogRepository();
    final maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    final odometerLogRepository = InMemoryOdometerLogRepository();
    await vehicleRepository.delete('test');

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
    await fuelLogRepository.create(
      FuelLogItemDto(
        id: 'fuel-1',
        vehicleId: 'vehicle-1',
        date: DateTime(2025, 5, 15),
        currentOdometerValue: 12500,
        amountOfLitres: 35.5,
        totalCost: 52.75,
        currency: 'USD',
      ),
    );
    await maintenanceHistoryRepository.create(
      MaintenanceHistoryItemDto(
        id: 'maintenance-1',
        vehicleId: 'vehicle-1',
        date: DateTime(2025, 4, 10),
        category: 'Service',
        note: 'Oil and filter change',
        cost: 85,
        currency: 'USD',
        attachmentReferences: ['/receipts/service.pdf'],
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
          maintenanceScheduleRepositoryProvider.overrideWithValue(
            InMemoryMaintenanceScheduleRepository(
              InMemoryMaintenanceHistoryRepository(),
            ),
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            odometerLogRepository,
          ),
          notificationRepositoryProvider.overrideWithValue(
            InMemoryNotificationRepository(),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            locale: ref.watch(appLocaleProvider),
            theme: ThemeData(
              platform: TargetPlatform.android,
              floatingActionButtonTheme: const FloatingActionButtonThemeData(
                elevation: 0,
                focusElevation: 0,
                hoverElevation: 0,
                highlightElevation: 0,
              ),
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => RepaintBoundary(
              key: const ValueKey('app-screenshot'),
              child: child!,
            ),
            home: const VehicleListScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _capture(tester, 'goldens/app_sections/vehicles.png');

    await tester.tap(find.text('Comet'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleDetailScreen), findsOneWidget);
    await _capture(tester, 'goldens/app_sections/vehicle_overview.png');

    await tester.tap(find.text('Fuel logs'));
    await tester.pumpAndSettle();
    await _capture(tester, 'goldens/app_sections/fuel_logs.png');

    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();
    await _capture(tester, 'goldens/app_sections/maintenance_history.png');

    await tester.tap(find.text('Service'));
    await tester.pumpAndSettle();
    expect(find.byType(MaintenanceHistoryDetailScreen), findsOneWidget);
    await _capture(tester, 'goldens/app_sections/maintenance_detail.png');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    await _capture(tester, 'goldens/app_sections/profile.png');
  });
}

Future<void> _capture(WidgetTester tester, String path) async {
  await expectLater(
    find.byKey(const ValueKey('app-screenshot')),
    matchesGoldenFile(path),
  );
}

class _TestDefaultCurrencyNotifier extends DefaultCurrencyNotifier {
  @override
  String build() => 'USD';

  @override
  Future<void> setDefaultCurrency(String currency) async {
    state = currency.trim().toUpperCase();
  }
}
