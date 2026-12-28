import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/widgets/vehicle_overview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  testWidgets('shows computed fuel statistics', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: LocalizedTestApp(
          home: Scaffold(
            body: VehicleOverview(
              vehicle: _vehicle(
                fuelLogs: [
                  _fuelLog(date: DateTime(2024, 1), odometer: 1500, litres: 20),
                  _fuelLog(date: DateTime(2024, 2), odometer: 2000, litres: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Current odometer'), findsOneWidget);
    expect(find.text('2000'), findsOneWidget);
    expect(find.text('Fuel statistics'), findsOneWidget);
    expect(find.text('40.00 L'), findsOneWidget);
    expect(find.text('0.040 L/km'), findsOneWidget);
    expect(find.text('25.0 km/L'), findsOneWidget);
    expect(
      find.text(Money.fromNum(0.05, isoCode: 'USD').toString()),
      findsOneWidget,
    );
  });

  testWidgets('shows unavailable per-kilometer stats without distance', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: LocalizedTestApp(
          home: Scaffold(body: VehicleOverview(vehicle: _vehicle())),
        ),
      ),
    );

    expect(find.text('Not available'), findsNWidgets(3));
  });

  testWidgets('creates an odometer log from the overview bottom sheet', (
    tester,
  ) async {
    final repository = InMemoryOdometerLogRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          odometerLogRepositoryProvider.overrideWithValue(repository),
        ],
        child: LocalizedTestApp(
          home: Scaffold(body: VehicleOverview(vehicle: _vehicle())),
        ),
      ),
    );

    await tester.tap(find.text('Add odometer log'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('odometer-log-value')),
      '24500',
    );
    await tester.tap(find.text('Save odometer log'));
    await tester.pumpAndSettle();

    final logs = await repository.getByVehicleId('vehicle-1');
    expect(logs, hasLength(1));
    expect(logs.single.odometerValue, 24500);
  });
}

Vehicle _vehicle({List<FuelLog> fuelLogs = const []}) => Vehicle(
  id: 'vehicle-1',
  make: 'Honda',
  model: 'Civic',
  year: 2022,
  plate: 'ABC123',
  vin: 'VIN123',
  startingOdometer: 1000,
  nickname: 'Comet',
  fuelLogs: fuelLogs,
);

FuelLog _fuelLog({
  required DateTime date,
  required int odometer,
  required double litres,
}) => FuelLog(
  id: 'fuel-$odometer',
  vehicleId: 'vehicle-1',
  date: date,
  currentOdometerValue: odometer,
  amountOfLitres: litres,
  totalCost: Money.fromNum(25, isoCode: 'USD'),
);
