import 'dart:typed_data';

import 'package:car_management_repository/car_management_repository.dart';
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
    final documentRepository = InMemoryMaintenanceDocumentRepository();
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
    await documentRepository.upload(
      vehicleId: 'vehicle-1',
      maintenanceHistoryId: 'maintenance-1',
      fileName: 'service.png',
      contentType: 'image/png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultCurrencyProvider.overrideWith(
            _TestDefaultCurrencyNotifier.new,
          ),
          maintenanceHistoryRepositoryProvider.overrideWithValue(repository),
          maintenanceDocumentRepositoryProvider.overrideWithValue(
            documentRepository,
          ),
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
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('service.png'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete document'));
    await tester.pumpAndSettle();
    expect(find.text('Delete service.png?'), findsOneWidget);
    await tester.tap(find.text('Delete document').last);
    await tester.pumpAndSettle();
    expect(
      await documentRepository.getByMaintenanceHistoryId('maintenance-1'),
      isEmpty,
    );
    expect(find.text('oil-change.pdf'), findsOneWidget);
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
}

class _TestDefaultCurrencyNotifier extends DefaultCurrencyNotifier {
  @override
  String build() => 'USD';

  @override
  Future<void> setDefaultCurrency(String currency) async {
    state = currency.trim().toUpperCase();
  }
}
