import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/models/maintenance_schedule.dart';
import 'package:car_management_app/models/odometer_log.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/models/vehicle_timeline_entry.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';

void main() {
  test(
    'builds a newest-first timeline across vehicle records and documents',
    () {
      final serviceRecord = MaintenanceHistory(
        id: 'maintenance-1',
        vehicleId: 'vehicle-1',
        date: DateTime(2026, 1, 3),
        note: 'Oil change',
        category: 'Service',
        cost: Money.fromNum(80, isoCode: 'USD'),
      );
      final vehicle = Vehicle(
        id: 'vehicle-1',
        make: 'Honda',
        model: 'Civic',
        year: 2022,
        plate: 'ABC123',
        vin: 'VIN123',
        startingOdometer: 12000,
        nickname: 'Comet',
        fuelLogs: [
          FuelLog(
            id: 'fuel-1',
            vehicleId: 'vehicle-1',
            date: DateTime(2026, 1, 1),
            currentOdometerValue: 12100,
            amountOfLitres: 35,
            totalCost: Money.fromNum(50, isoCode: 'USD'),
          ),
        ],
        odometerLogs: [
          OdometerLog(
            id: 'odometer-1',
            vehicleId: 'vehicle-1',
            date: DateTime(2026, 1, 2),
            odometerValue: 12050,
          ),
        ],
        maintenanceHistory: [serviceRecord],
      );
      final schedule = MaintenanceSchedule(
        id: 'schedule-1',
        vehicleId: 'vehicle-1',
        category: 'Insurance',
        note: '',
        dueDate: DateTime(2026, 1, 4),
        dueOdometer: null,
        recurrenceDays: null,
        recurrenceOdometer: null,
        isActive: true,
        completedAt: null,
      );
      final undatedSchedule = MaintenanceSchedule(
        id: 'schedule-undated',
        vehicleId: 'vehicle-1',
        category: 'Odometer reminder',
        note: '',
        dueDate: null,
        dueOdometer: 20000,
        recurrenceDays: null,
        recurrenceOdometer: null,
        isActive: true,
        completedAt: null,
      );
      final document = MaintenanceDocumentItemDto(
        id: 'document-1',
        vehicleId: 'vehicle-1',
        maintenanceHistoryId: 'maintenance-1',
        storagePath: 'owner/vehicle/maintenance/document/receipt.pdf',
        fileName: 'receipt.pdf',
        contentType: 'application/pdf',
        fileSize: 1024,
        createdAt: DateTime(2026, 1, 5),
      );

      final entries = buildVehicleTimeline(
        vehicle: vehicle,
        schedules: [schedule, undatedSchedule],
        documents: [document],
      );

      expect(entries.map((entry) => entry.type), [
        VehicleTimelineEntryType.document,
        VehicleTimelineEntryType.schedule,
        VehicleTimelineEntryType.maintenance,
        VehicleTimelineEntryType.odometer,
        VehicleTimelineEntryType.fuel,
      ]);
      final documentEntry = entries.first as DocumentTimelineEntry;
      expect(documentEntry.document, same(document));
      expect(documentEntry.maintenanceRecord, same(serviceRecord));
      expect(entries.map((entry) => entry.date).toList(), [
        DateTime(2026, 1, 5),
        DateTime(2026, 1, 4),
        DateTime(2026, 1, 3),
        DateTime(2026, 1, 2),
        DateTime(2026, 1, 1),
      ]);
    },
  );
}
