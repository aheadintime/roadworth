import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/odometer_log.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';

const startingVehicle = Vehicle(
  id: 'vehicle-1',
  make: 'Make',
  model: 'Model',
  year: 2024,
  plate: 'ABC123',
  vin: 'VIN123',
  startingOdometer: 1000,
  nickname: 'Car',
);

void main() {
  test('lastTrackedOdometer falls back to starting odometer', () {
    expect(startingVehicle.lastTrackedOdometer, 1000);
  });

  test('lastTrackedOdometer uses the most recently dated fuel log', () {
    final vehicle = Vehicle(
      id: startingVehicle.id,
      make: startingVehicle.make,
      model: startingVehicle.model,
      year: startingVehicle.year,
      plate: startingVehicle.plate,
      vin: startingVehicle.vin,
      startingOdometer: startingVehicle.startingOdometer,
      nickname: startingVehicle.nickname,
      fuelLogs: [
        _fuelLog(date: DateTime(2024, 2), odometer: 1200),
        _fuelLog(date: DateTime(2024, 1), odometer: 1500),
      ],
    );

    expect(vehicle.lastTrackedOdometer, 1200);
  });

  test('lastTrackedOdometer prefers the most recent odometer log', () {
    final vehicle = Vehicle(
      id: startingVehicle.id,
      make: startingVehicle.make,
      model: startingVehicle.model,
      year: startingVehicle.year,
      plate: startingVehicle.plate,
      vin: startingVehicle.vin,
      startingOdometer: startingVehicle.startingOdometer,
      nickname: startingVehicle.nickname,
      fuelLogs: [_fuelLog(date: DateTime(2024, 3), odometer: 1800)],
      odometerLogs: [
        _odometerLog(date: DateTime(2024, 2), value: 1600),
        _odometerLog(date: DateTime(2024, 4), value: 1900),
      ],
    );

    expect(vehicle.lastTrackedOdometer, 1900);
  });

  test('calculates total fuel usage and per-kilometer values', () {
    final vehicle = _vehicle([
      _fuelLog(date: DateTime(2024, 1), odometer: 2000, litres: 25, cost: 35),
      _fuelLog(date: DateTime(2024, 2), odometer: 3000, litres: 15, cost: 25),
    ]);

    expect(vehicle.totalFuelUsage, 40);
    expect(vehicle.fuelConsumptionPerKm, 0.015);
    expect(vehicle.kilometersPerLitre, closeTo(66.67, 0.01));
    expect(vehicle.fuelCostPerKm, Money.fromNum(0.03, isoCode: 'USD'));
  });

  test('fuel statistics are unavailable when an odometer log intervenes', () {
    final vehicle = Vehicle(
      id: startingVehicle.id,
      make: startingVehicle.make,
      model: startingVehicle.model,
      year: startingVehicle.year,
      plate: startingVehicle.plate,
      vin: startingVehicle.vin,
      startingOdometer: startingVehicle.startingOdometer,
      nickname: startingVehicle.nickname,
      fuelLogs: [
        _fuelLog(date: DateTime(2024, 1), odometer: 1500, litres: 10, cost: 20),
        _fuelLog(date: DateTime(2024, 3), odometer: 2000, litres: 20, cost: 40),
      ],
      odometerLogs: [_odometerLog(date: DateTime(2024, 2), value: 1750)],
    );

    expect(vehicle.lastTrackedOdometer, 2000);
    expect(vehicle.totalFuelUsage, 30);
    expect(vehicle.fuelConsumptionPerKm, isNull);
    expect(vehicle.kilometersPerLitre, isNull);
    expect(vehicle.fuelCostPerKm, isNull);
  });

  test('fuel statistics resume after two consecutive fuel log readings', () {
    final vehicle = Vehicle(
      id: startingVehicle.id,
      make: startingVehicle.make,
      model: startingVehicle.model,
      year: startingVehicle.year,
      plate: startingVehicle.plate,
      vin: startingVehicle.vin,
      startingOdometer: startingVehicle.startingOdometer,
      nickname: startingVehicle.nickname,
      fuelLogs: [
        _fuelLog(date: DateTime(2024, 1), odometer: 1500, litres: 10, cost: 20),
        _fuelLog(date: DateTime(2024, 3), odometer: 2000, litres: 20, cost: 40),
        _fuelLog(date: DateTime(2024, 4), odometer: 2500, litres: 15, cost: 35),
      ],
      odometerLogs: [_odometerLog(date: DateTime(2024, 2), value: 1750)],
    );

    expect(vehicle.fuelConsumptionPerKm, 0.03);
    expect(vehicle.kilometersPerLitre, closeTo(33.33, 0.01));
    expect(vehicle.fuelCostPerKm, Money.fromNum(0.07, isoCode: 'USD'));
  });

  test('fuel cost per kilometer uses currency-aware money arithmetic', () {
    final vehicle = _vehicle([
      _fuelLog(date: DateTime(2024, 1), odometer: 1005, cost: 0.1),
      _fuelLog(date: DateTime(2024, 2), odometer: 1010, cost: 0.2),
    ]);

    expect(vehicle.fuelCostPerKm, Money.fromNum(0.04, isoCode: 'USD'));
  });

  test('per-kilometer values are null until two fuel logs exist', () {
    final vehicle = _vehicle([
      _fuelLog(date: DateTime(2024), odometer: 1000, litres: 20, cost: 30),
    ]);

    expect(vehicle.fuelConsumptionPerKm, isNull);
    expect(vehicle.kilometersPerLitre, isNull);
    expect(vehicle.fuelCostPerKm, isNull);
  });

  test('kilometers per litre is null when no fuel was consumed', () {
    final vehicle = _vehicle([
      _fuelLog(date: DateTime(2024, 1), odometer: 1500),
      _fuelLog(date: DateTime(2024, 2), odometer: 2000, litres: 0),
    ]);

    expect(vehicle.kilometersPerLitre, isNull);
  });

  test('fuel cost per kilometer uses the latest log currency', () {
    final vehicle = _vehicle([
      _fuelLog(date: DateTime(2024, 1), odometer: 1500, litres: 20, cost: 30),
      _fuelLog(
        date: DateTime(2024, 2),
        odometer: 2000,
        litres: 20,
        cost: 30,
        currency: 'EUR',
      ),
    ]);

    expect(vehicle.fuelConsumptionPerKm, 0.04);
    expect(vehicle.fuelCostPerKm, Money.fromNum(0.06, isoCode: 'EUR'));
  });
}

Vehicle _vehicle(List<FuelLog> fuelLogs) => Vehicle(
  id: startingVehicle.id,
  make: startingVehicle.make,
  model: startingVehicle.model,
  year: startingVehicle.year,
  plate: startingVehicle.plate,
  vin: startingVehicle.vin,
  startingOdometer: startingVehicle.startingOdometer,
  nickname: startingVehicle.nickname,
  fuelLogs: fuelLogs,
);

FuelLog _fuelLog({
  required DateTime date,
  required int odometer,
  double litres = 20,
  double cost = 30,
  String currency = 'USD',
}) => FuelLog(
  id: 'fuel-$odometer',
  vehicleId: 'vehicle-1',
  date: date,
  currentOdometerValue: odometer,
  amountOfLitres: litres,
  totalCost: Money.fromNum(cost, isoCode: currency),
);

OdometerLog _odometerLog({required DateTime date, required int value}) =>
    OdometerLog(
      id: 'odometer-$value',
      vehicleId: 'vehicle-1',
      date: date,
      odometerValue: value,
    );
