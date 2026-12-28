import 'package:money2/money2.dart';

import 'fuel_log.dart';
import 'maintenance_history.dart';
import 'odometer_log.dart';

typedef _OdometerReading = ({
  DateTime date,
  int value,
  FuelLog? fuelLog,
});

class Vehicle {
  const Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.plate,
    required this.vin,
    required this.startingOdometer,
    required this.nickname,
    this.fuelLogs = const [],
    this.maintenanceHistory = const [],
    this.odometerLogs = const [],
  });

  final String id;
  final String make;
  final String model;
  final int year;
  final String plate;
  final String vin;
  final int startingOdometer;
  final String nickname;
  final List<FuelLog> fuelLogs;
  final List<MaintenanceHistory> maintenanceHistory;
  final List<OdometerLog> odometerLogs;

  List<_OdometerReading> get _odometerReadings {
    final readings = <_OdometerReading>[
      for (final log in fuelLogs)
        (date: log.date, value: log.currentOdometerValue, fuelLog: log),
      for (final log in odometerLogs)
        (date: log.date, value: log.odometerValue, fuelLog: null),
    ];
    readings.sort((first, second) {
      final dateOrder = first.date.compareTo(second.date);
      if (dateOrder != 0) {
        return dateOrder;
      }
      return first.value.compareTo(second.value);
    });
    return readings;
  }

  int get lastTrackedOdometer {
    final readings = _odometerReadings;
    return readings.isEmpty ? startingOdometer : readings.last.value;
  }

  double get totalFuelUsage =>
      fuelLogs.fold(0.0, (total, log) => total + log.amountOfLitres);

  ({FuelLog latestLog, int distanceTravelled})? get _latestFuelLogInterval {
    final readings = _odometerReadings;
    if (readings.length < 2) {
      return null;
    }

    final previousReading = readings[readings.length - 2];
    final latestReading = readings.last;
    final previousLog = previousReading.fuelLog;
    final latestLog = latestReading.fuelLog;
    if (previousLog == null || latestLog == null) {
      return null;
    }

    final distanceTravelled = latestReading.value - previousReading.value;
    if (distanceTravelled <= 0) {
      return null;
    }

    return (latestLog: latestLog, distanceTravelled: distanceTravelled);
  }

  double? get fuelConsumptionPerKm {
    final interval = _latestFuelLogInterval;
    if (interval == null) {
      return null;
    }
    return interval.latestLog.amountOfLitres / interval.distanceTravelled;
  }

  double? get kilometersPerLitre {
    final interval = _latestFuelLogInterval;
    if (interval == null || interval.latestLog.amountOfLitres <= 0) {
      return null;
    }
    return interval.distanceTravelled / interval.latestLog.amountOfLitres;
  }

  Money? get fuelCostPerKm {
    final interval = _latestFuelLogInterval;
    if (interval == null) {
      return null;
    }

    return interval.latestLog.totalCost / interval.distanceTravelled;
  }
}
