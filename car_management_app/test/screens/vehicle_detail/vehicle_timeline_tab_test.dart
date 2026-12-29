import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/models/vehicle_timeline_entry.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/maintenance_history_detail/maintenance_history_detail.dart';
import 'package:car_management_app/screens/vehicle_detail/vehicle_timeline_tab.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  testWidgets('searches activity and opens its maintenance source record', (
    tester,
  ) async {
    final serviceRecord = MaintenanceHistory(
      id: 'maintenance-1',
      vehicleId: 'vehicle-1',
      date: DateTime(2026, 1, 3),
      note: 'Oil change',
      category: 'Service',
      cost: Money.fromNum(80, isoCode: 'USD'),
    );
    final entries = [
      FuelTimelineEntry(
        FuelLog(
          id: 'fuel-1',
          vehicleId: 'vehicle-1',
          date: DateTime(2026, 1, 1),
          currentOdometerValue: 12100,
          amountOfLitres: 35,
          totalCost: Money.fromNum(50, isoCode: 'USD'),
        ),
      ),
      MaintenanceTimelineEntry(serviceRecord),
    ];
    final documentRepository = InMemoryMaintenanceDocumentRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vehicleTimelineProvider('vehicle-1')
              .overrideWith((ref) async => entries),
          maintenanceDocumentRepositoryProvider.overrideWithValue(
            documentRepository,
          ),
        ],
        child: const LocalizedTestApp(
          home: Scaffold(body: VehicleTimelineTab(vehicleId: 'vehicle-1')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fuel log'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('timeline-search')),
      'service',
    );
    await tester.pumpAndSettle();
    expect(find.text('Fuel log'), findsNothing);
    expect(find.text('Service'), findsOneWidget);

    await tester.ensureVisible(find.text('Service'));
    await tester.tap(find.text('Service'));
    await tester.pumpAndSettle();
    expect(find.byType(MaintenanceHistoryDetailScreen), findsOneWidget);
    expect(find.text('Oil change'), findsOneWidget);
  });
}
