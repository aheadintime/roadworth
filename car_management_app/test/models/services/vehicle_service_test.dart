import 'package:car_management_repository/car_management_repository.dart';
import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/models/odometer_log.dart';
import 'package:car_management_app/services/vehicle_service.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';

void main() {
  late InMemoryVehicleRepository vehicleRepository;
  late InMemoryFuelLogRepository fuelLogRepository;
  late InMemoryMaintenanceHistoryRepository maintenanceHistoryRepository;
  late InMemoryOdometerLogRepository odometerLogRepository;
  late VehicleService service;

  setUp(() {
    vehicleRepository = InMemoryVehicleRepository();
    fuelLogRepository = InMemoryFuelLogRepository();
    maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    odometerLogRepository = InMemoryOdometerLogRepository();
    service = VehicleService(
      vehicleRepository,
      fuelLogRepository,
      maintenanceHistoryRepository,
      odometerLogRepository,
    );
  });

  test(
    'create, update, and delete persist the vehicle and its records',
    () async {
      final created = await service.create(
        Vehicle(
          id: 'vehicle-1',
          make: 'Make',
          model: 'Model',
          year: 2024,
          plate: 'ABC123',
          vin: 'VIN123',
          startingOdometer: 100,
          nickname: 'Car',
          fuelLogs: [_fuelLog(totalCost: 50)],
          maintenanceHistory: [_maintenanceHistory()],
          odometerLogs: [_odometerLog(value: 250)],
        ),
      );

      expect(created, isA<Vehicle>());
      expect(created.fuelLogs.single.totalCost.toDouble(), 50);
      expect(created.maintenanceHistory.single.note, 'Oil change');
      expect(created.maintenanceHistory.single.date, DateTime(2024, 2, 3));
      expect(created.maintenanceHistory.single.cost.toDouble(), 80);
      expect(created.maintenanceHistory.single.cost.currency.isoCode, 'EUR');
      expect(created.maintenanceHistory.single.attachmentReferences, [
        '/receipts/oil-change.pdf',
        'https://example.com/photo.jpg',
      ]);
      expect(created.odometerLogs.single.odometerValue, 250);
      expect(created.lastTrackedOdometer, 250);

      final updated = await service.update(
        'vehicle-1',
        Vehicle(
          id: 'vehicle-1',
          make: 'Make',
          model: 'Model',
          year: 2024,
          plate: 'ABC123',
          vin: 'VIN123',
          startingOdometer: 100,
          nickname: 'Car',
          fuelLogs: [_fuelLog(totalCost: 60)],
        ),
      );

      expect(updated.fuelLogs.single.totalCost.toDouble(), 60);
      expect(updated.maintenanceHistory, isEmpty);

      await service.delete('vehicle-1');

      expect(await service.getById('vehicle-1'), isNull);
      expect(await fuelLogRepository.getByVehicleId('vehicle-1'), isEmpty);
      expect(
        await maintenanceHistoryRepository.getByVehicleId('vehicle-1'),
        isEmpty,
      );
      expect(await odometerLogRepository.getByVehicleId('vehicle-1'), isEmpty);
    },
  );
}

FuelLog _fuelLog({required double totalCost}) => FuelLog(
  id: 'fuel-1',
  vehicleId: 'vehicle-1',
  date: DateTime(2024),
  currentOdometerValue: 200,
  amountOfLitres: 30,
  totalCost: Money.fromNum(totalCost, isoCode: 'USD'),
);

MaintenanceHistory _maintenanceHistory() => MaintenanceHistory(
  id: 'maintenance-1',
  vehicleId: 'vehicle-1',
  date: DateTime(2024, 2, 3),
  note: 'Oil change',
  category: 'Service',
  cost: Money.fromNum(80, isoCode: 'EUR'),
  attachmentReferences: [
    '/receipts/oil-change.pdf',
    'https://example.com/photo.jpg',
  ],
);

OdometerLog _odometerLog({required int value}) => OdometerLog(
  id: 'odometer-$value',
  vehicleId: 'vehicle-1',
  date: DateTime(2024),
  odometerValue: value,
);
