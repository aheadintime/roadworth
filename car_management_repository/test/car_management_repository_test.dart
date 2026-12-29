import 'package:car_management_repository/car_management_repository.dart';
import 'package:test/test.dart';

void main() {
  group('in-memory vehicle repository', () {
    test('creates, reads, updates, and deletes vehicles', () async {
      final repository = InMemoryVehicleRepository();
      await repository.delete('test');
      const vehicle = VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2020,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Daily',
      );

      expect(await repository.getAll(), isEmpty);
      expect(await repository.create(vehicle), vehicle);
      expect(await repository.getById('vehicle-1'), vehicle);

      const updated = VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Accord',
        year: 2021,
        plate: 'XYZ789',
        vin: 'VIN456',
        startingOdometer: 12500,
        nickname: 'Updated',
      );
      expect(await repository.update('vehicle-1', updated), updated);
      expect((await repository.getAll()).single.model, 'Accord');

      await repository.delete('vehicle-1');
      expect(await repository.getById('vehicle-1'), isNull);
    });

    test('rejects duplicate IDs and mismatched update IDs', () async {
      final repository = InMemoryVehicleRepository();
      await repository.delete('test');
      const vehicle = VehicleDto(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2020,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Daily',
      );

      await repository.create(vehicle);
      await expectLater(repository.create(vehicle), throwsStateError);
      await expectLater(
        repository.update(
          'vehicle-1',
          const VehicleDto(
            id: 'vehicle-2',
            make: 'Honda',
            model: 'Civic',
            year: 2020,
            plate: 'ABC123',
            vin: 'VIN123',
            startingOdometer: 12000,
            nickname: 'Daily',
          ),
        ),
        throwsArgumentError,
      );
      await expectLater(
        repository.update('missing', vehicle),
        throwsStateError,
      );
    });
  });

  group('in-memory vehicle log repositories', () {
    test('filters logs and exposes read-only result lists', () async {
      final fuelLogs = InMemoryFuelLogRepository();
      final fuel = FuelLogItemDto(
        id: 'fuel-1',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 2),
        currentOdometerValue: 12500,
        amountOfLitres: 42.5,
        totalCost: 68.75,
        currency: 'EUR',
      );

      await fuelLogs.create(fuel);
      await fuelLogs.create(
        FuelLogItemDto(
          id: 'fuel-2',
          vehicleId: 'vehicle-2',
          date: DateTime.utc(2026, 1, 3),
          currentOdometerValue: 13000,
          amountOfLitres: 40,
          totalCost: 64,
          currency: 'EUR',
        ),
      );

      final vehicleLogs = await fuelLogs.getByVehicleId('vehicle-1');
      expect(vehicleLogs, [fuel]);
      expect(() => vehicleLogs.clear(), throwsUnsupportedError);
    });

    test('supports odometer and maintenance repositories', () async {
      final odometerLogs = InMemoryOdometerLogRepository();
      final maintenance = InMemoryMaintenanceHistoryRepository();
      final odometer = OdometerLogDto(
        id: 'odometer-1',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 2),
        odometerValue: 12500,
      );
      final maintenanceItem = MaintenanceHistoryItemDto(
        id: 'maintenance-1',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 2),
        note: 'Oil change',
        category: 'service',
        cost: 99.5,
        currency: 'EUR',
      );

      expect(await odometerLogs.create(odometer), odometer);
      expect(await odometerLogs.getByVehicleId('vehicle-1'), [odometer]);
      expect(await maintenance.create(maintenanceItem), maintenanceItem);
      expect(await maintenance.getByVehicleId('vehicle-1'), [maintenanceItem]);
    });
  });

  group('in-memory maintenance schedule repository', () {
    test('completion logs history and advances recurring thresholds', () async {
      final history = InMemoryMaintenanceHistoryRepository();
      final schedules = InMemoryMaintenanceScheduleRepository(history);
      final completedAt = DateTime.utc(2026, 12, 28, 12);
      final schedule = MaintenanceScheduleDto(
        id: 'schedule-1',
        vehicleId: 'vehicle-1',
        category: 'Oil change',
        note: 'Synthetic oil',
        dueDate: null,
        dueOdometer: 20000,
        recurrenceDays: null,
        recurrenceOdometer: 5000,
        isActive: true,
        completedAt: null,
      );
      await schedules.create(schedule);

      await schedules.complete(
        scheduleId: schedule.id,
        completedAt: completedAt,
        odometerValue: 20000,
        cost: 85,
        currency: 'EUR',
        note: schedule.note,
      );

      final updated = await schedules.getById(schedule.id);
      expect(updated!.isActive, isTrue);
      expect(updated.dueDate, isNull);
      expect(updated.dueOdometer, 25000);
      expect(updated.completedAt, completedAt);
      expect(await history.getByVehicleId('vehicle-1'), hasLength(1));
      final record = (await history.getByVehicleId('vehicle-1')).single;
      expect(record.category, 'Oil change');
      expect(record.cost, 85);
      expect(record.currency, 'EUR');
      expect(record.note, 'Synthetic oil');
    });

    test('completion deactivates a one-time schedule', () async {
      final history = InMemoryMaintenanceHistoryRepository();
      final schedules = InMemoryMaintenanceScheduleRepository(history);
      final completedAt = DateTime.utc(2026, 12, 28, 12);
      final schedule = MaintenanceScheduleDto(
        id: 'schedule-once',
        vehicleId: 'vehicle-1',
        category: 'Inspection',
        note: '',
        dueDate: null,
        dueOdometer: 20000,
        recurrenceDays: null,
        recurrenceOdometer: null,
        isActive: true,
        completedAt: null,
      );
      await schedules.create(schedule);

      await schedules.complete(
        scheduleId: schedule.id,
        completedAt: completedAt,
        odometerValue: 20000,
        cost: 0,
        currency: 'USD',
        note: '',
      );

      expect((await schedules.getById(schedule.id))!.isActive, isFalse);
      expect(await history.getByVehicleId('vehicle-1'), hasLength(1));
    });

    test(
      'completing a recurring reminder advances without creating history',
      () async {
        final history = InMemoryMaintenanceHistoryRepository();
        final schedules = InMemoryMaintenanceScheduleRepository(history);
        final completedAt = DateTime.utc(2024, 2, 29, 12);
        final schedule = MaintenanceScheduleDto(
          id: 'tax-reminder',
          vehicleId: 'vehicle-1',
          scheduleType: 'vehicle_tax',
          category: 'Annual road tax',
          note: '',
          dueDate: DateTime.utc(2024, 2, 29),
          dueOdometer: null,
          recurrenceDays: null,
          recurrenceMonths: 12,
          recurrenceOdometer: null,
          isActive: true,
          completedAt: null,
        );
        await schedules.create(schedule);

        await schedules.complete(
          scheduleId: schedule.id,
          completedAt: completedAt,
          odometerValue: 20000,
          cost: 0,
          currency: 'USD',
          note: '',
        );

        final updated = await schedules.getById(schedule.id);
        expect(updated!.isActive, isTrue);
        expect(updated.dueDate, DateTime.utc(2025, 2, 28, 12));
        expect(await history.getByVehicleId('vehicle-1'), isEmpty);
      },
    );
  });

  group('in-memory notification repository', () {
    test('orders notifications and marks unread items as read', () async {
      final repository = InMemoryNotificationRepository([
        NotificationDeliveryDto(
          id: 'notification-old',
          vehicleId: 'vehicle-1',
          vehicleName: 'Daily',
          kind: NotificationKind.maintenanceDue,
          sentAt: DateTime.utc(2026, 1, 1),
          readAt: DateTime.utc(2026, 1, 2),
          maintenanceCategory: 'Oil change',
        ),
        NotificationDeliveryDto(
          id: 'notification-new',
          vehicleId: 'vehicle-1',
          vehicleName: 'Daily',
          kind: NotificationKind.odometerInactive,
          sentAt: DateTime.utc(2026, 1, 3),
          readAt: null,
        ),
      ]);

      expect(await repository.getUnreadCount(), 1);
      expect((await repository.getSentNotifications()).map((item) => item.id), [
        'notification-new',
        'notification-old',
      ]);

      await repository.markAsRead('notification-new');
      expect(await repository.getUnreadCount(), 0);
      expect((await repository.getSentNotifications()).first.readAt, isNotNull);
      await repository.markAsRead('notification-new');
      await expectLater(repository.markAsRead('missing'), throwsStateError);
    });
  });
}
