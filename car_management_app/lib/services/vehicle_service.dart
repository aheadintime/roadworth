import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/models/odometer_log.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:money2/money2.dart';

class VehicleService {
  const VehicleService(
    this._vehicleRepository,
    this._fuelLogRepository,
    this._maintenanceHistoryRepository,
    this._odometerLogRepository,
  );

  final VehicleRepository _vehicleRepository;
  final FuelLogRepository _fuelLogRepository;
  final MaintenanceHistoryRepository _maintenanceHistoryRepository;
  final OdometerLogRepository _odometerLogRepository;

  Future<List<Vehicle>> getAll() async {
    final vehicles = await _vehicleRepository.getAll();
    return Future.wait(vehicles.map(_toModel));
  }

  Future<Vehicle?> getById(String id) async {
    final vehicle = await _vehicleRepository.getById(id);
    if (vehicle == null) {
      return null;
    }
    return _toModel(vehicle);
  }

  Future<Vehicle> create(Vehicle vehicle) async {
    _validateChildIds(vehicle);
    final created = await _vehicleRepository.create(_toDto(vehicle));
    await _replaceFuelLogs(vehicle);
    await _replaceMaintenanceHistory(vehicle);
    await _replaceOdometerLogs(vehicle);
    return _toModel(created);
  }

  Future<Vehicle> update(String id, Vehicle vehicle) async {
    if (vehicle.id != id) {
      throw ArgumentError.value(vehicle.id, 'vehicle.id', 'Must match $id.');
    }
    _validateChildIds(vehicle);
    final updated = await _vehicleRepository.update(id, _toDto(vehicle));
    await _replaceFuelLogs(vehicle);
    await _replaceMaintenanceHistory(vehicle);
    await _replaceOdometerLogs(vehicle);
    return _toModel(updated);
  }

  Future<void> delete(String id) async {
    final fuelLogs = await _fuelLogRepository.getByVehicleId(id);
    final maintenanceHistory = await _maintenanceHistoryRepository
        .getByVehicleId(id);
    final odometerLogs = await _odometerLogRepository.getByVehicleId(id);
    for (final fuelLog in fuelLogs) {
      await _fuelLogRepository.delete(fuelLog.id);
    }
    for (final item in maintenanceHistory) {
      await _maintenanceHistoryRepository.delete(item.id);
    }
    for (final item in odometerLogs) {
      await _odometerLogRepository.delete(item.id);
    }
    await _vehicleRepository.delete(id);
  }

  Future<Vehicle> _toModel(VehicleDto vehicle) async {
    final fuelLogs = await _fuelLogRepository.getByVehicleId(vehicle.id);
    final maintenanceHistory = await _maintenanceHistoryRepository
        .getByVehicleId(vehicle.id);
    final odometerLogs = await _odometerLogRepository.getByVehicleId(
      vehicle.id,
    );

    return Vehicle(
      id: vehicle.id,
      make: vehicle.make,
      model: vehicle.model,
      year: vehicle.year,
      plate: vehicle.plate,
      vin: vehicle.vin,
      startingOdometer: vehicle.startingOdometer,
      nickname: vehicle.nickname,
      fuelLogs: fuelLogs
          .map(
            (item) => FuelLog(
              id: item.id,
              vehicleId: item.vehicleId,
              date: item.date,
              currentOdometerValue: item.currentOdometerValue,
              amountOfLitres: item.amountOfLitres,
              totalCost: Money.fromNum(item.totalCost, isoCode: item.currency),
            ),
          )
          .toList(),
      maintenanceHistory: maintenanceHistory
          .map(
            (item) => MaintenanceHistory(
              id: item.id,
              vehicleId: item.vehicleId,
              date: item.date,
              note: item.note,
              category: item.category,
              cost: Money.fromNum(item.cost, isoCode: item.currency),
              attachmentReferences: item.attachmentReferences,
            ),
          )
          .toList(),
      odometerLogs: odometerLogs
          .map(
            (item) => OdometerLog(
              id: item.id,
              vehicleId: item.vehicleId,
              date: item.date,
              odometerValue: item.odometerValue,
            ),
          )
          .toList(),
    );
  }

  VehicleDto _toDto(Vehicle vehicle) => VehicleDto(
    id: vehicle.id,
    make: vehicle.make,
    model: vehicle.model,
    year: vehicle.year,
    plate: vehicle.plate,
    vin: vehicle.vin,
    startingOdometer: vehicle.startingOdometer,
    nickname: vehicle.nickname,
  );

  Future<void> _replaceFuelLogs(Vehicle vehicle) async {
    final existing = await _fuelLogRepository.getByVehicleId(vehicle.id);
    final existingById = {for (final item in existing) item.id: item};
    final incomingIds = vehicle.fuelLogs.map((item) => item.id).toSet();

    for (final item in existing) {
      if (!incomingIds.contains(item.id)) {
        await _fuelLogRepository.delete(item.id);
      }
    }

    for (final item in vehicle.fuelLogs) {
      final dto = FuelLogItemDto(
        id: item.id,
        vehicleId: vehicle.id,
        date: item.date,
        currentOdometerValue: item.currentOdometerValue,
        amountOfLitres: item.amountOfLitres,
        totalCost: item.totalCost.toDouble(),
        currency: item.totalCost.currency.isoCode,
      );
      if (existingById.containsKey(item.id)) {
        await _fuelLogRepository.update(item.id, dto);
      } else {
        await _fuelLogRepository.create(dto);
      }
    }
  }

  Future<void> _replaceMaintenanceHistory(Vehicle vehicle) async {
    final existing = await _maintenanceHistoryRepository.getByVehicleId(
      vehicle.id,
    );
    final existingById = {for (final item in existing) item.id: item};
    final incomingIds = vehicle.maintenanceHistory
        .map((item) => item.id)
        .toSet();

    for (final item in existing) {
      if (!incomingIds.contains(item.id)) {
        await _maintenanceHistoryRepository.delete(item.id);
      }
    }

    for (final item in vehicle.maintenanceHistory) {
      final dto = MaintenanceHistoryItemDto(
        id: item.id,
        vehicleId: vehicle.id,
        date: item.date,
        note: item.note,
        category: item.category,
        cost: item.cost.toDouble(),
        currency: item.cost.currency.isoCode,
        attachmentReferences: item.attachmentReferences,
      );
      if (existingById.containsKey(item.id)) {
        await _maintenanceHistoryRepository.update(item.id, dto);
      } else {
        await _maintenanceHistoryRepository.create(dto);
      }
    }
  }

  Future<void> _replaceOdometerLogs(Vehicle vehicle) async {
    final existing = await _odometerLogRepository.getByVehicleId(vehicle.id);
    final existingById = {for (final item in existing) item.id: item};
    final incomingIds = vehicle.odometerLogs.map((item) => item.id).toSet();

    for (final item in existing) {
      if (!incomingIds.contains(item.id)) {
        await _odometerLogRepository.delete(item.id);
      }
    }

    for (final item in vehicle.odometerLogs) {
      final dto = OdometerLogDto(
        id: item.id,
        vehicleId: vehicle.id,
        date: item.date,
        odometerValue: item.odometerValue,
      );
      if (existingById.containsKey(item.id)) {
        await _odometerLogRepository.update(item.id, dto);
      } else {
        await _odometerLogRepository.create(dto);
      }
    }
  }

  void _validateChildIds(Vehicle vehicle) {
    _ensureUniqueIds(vehicle.fuelLogs.map((item) => item.id), 'fuel log');
    _ensureUniqueIds(
      vehicle.maintenanceHistory.map((item) => item.id),
      'maintenance history item',
    );
    _ensureUniqueIds(
      vehicle.odometerLogs.map((item) => item.id),
      'odometer log',
    );
  }

  void _ensureUniqueIds(Iterable<String> ids, String itemType) {
    final seen = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) {
        throw ArgumentError('Duplicate $itemType ID: $id.');
      }
    }
  }
}
