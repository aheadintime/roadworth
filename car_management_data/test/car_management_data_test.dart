import 'package:car_management_data/car_management_data.dart';
import 'package:test/test.dart';

void main() {
  group('DTO serialization', () {
    test('round-trips vehicle data through maps and JSON', () {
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

      expect(VehicleDtoMapper.fromMap(vehicle.toMap()), vehicle);
      expect(VehicleDtoMapper.fromJson(vehicle.toJson()), vehicle);
    });

    test('round-trips fuel log data through maps and JSON', () {
      final log = FuelLogItemDto(
        id: 'fuel-1',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 2, 3, 4, 5),
        currentOdometerValue: 12500,
        amountOfLitres: 42.5,
        totalCost: 68.75,
        currency: 'EUR',
      );

      expect(FuelLogItemDtoMapper.fromMap(log.toMap()), log);
      expect(FuelLogItemDtoMapper.fromJson(log.toJson()), log);
    });

    test('round-trips odometer data through maps and JSON', () {
      final log = OdometerLogDto(
        id: 'odometer-1',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 2, 3, 4, 5),
        odometerValue: 12500,
      );

      expect(OdometerLogDtoMapper.fromMap(log.toMap()), log);
      expect(OdometerLogDtoMapper.fromJson(log.toJson()), log);
    });

    test('round-trips maintenance data and defaults attachments', () {
      final item = MaintenanceHistoryItemDto(
        id: 'maintenance-1',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 2, 3, 4, 5),
        note: 'Oil change',
        category: 'service',
        cost: 99.5,
        currency: 'EUR',
        attachmentReferences: const ['receipt.pdf'],
      );
      final withoutAttachments = MaintenanceHistoryItemDto(
        id: 'maintenance-2',
        vehicleId: 'vehicle-1',
        date: DateTime.utc(2026, 1, 3),
        note: 'Inspection',
        category: 'inspection',
        cost: 40,
        currency: 'EUR',
      );

      expect(MaintenanceHistoryItemDtoMapper.fromMap(item.toMap()), item);
      expect(MaintenanceHistoryItemDtoMapper.fromJson(item.toJson()), item);
      expect(withoutAttachments.attachmentReferences, isEmpty);
    });

    test('round-trips a maintenance schedule with optional due thresholds', () {
      final schedule = MaintenanceScheduleDto(
        id: 'schedule-1',
        vehicleId: 'vehicle-1',
        scheduleType: 'insurance',
        category: 'Annual policy',
        note: '',
        dueDate: DateTime.utc(2027, 1, 2),
        dueOdometer: null,
        recurrenceDays: null,
        recurrenceMonths: 12,
        recurrenceOdometer: null,
        isActive: true,
        completedAt: null,
      );

      expect(MaintenanceScheduleDtoMapper.fromMap(schedule.toMap()), schedule);
      expect(
        MaintenanceScheduleDtoMapper.fromJson(schedule.toJson()),
        schedule,
      );
    });
  });
}
