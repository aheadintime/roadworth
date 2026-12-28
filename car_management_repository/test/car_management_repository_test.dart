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
}
