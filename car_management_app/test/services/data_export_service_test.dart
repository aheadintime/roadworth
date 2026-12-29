import 'dart:convert';
import 'dart:typed_data';

import 'package:car_management_app/services/data_export_service.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryVehicleRepository vehicleRepository;
  late InMemoryFuelLogRepository fuelLogRepository;
  late InMemoryOdometerLogRepository odometerLogRepository;
  late InMemoryMaintenanceHistoryRepository maintenanceHistoryRepository;
  late InMemoryMaintenanceScheduleRepository maintenanceScheduleRepository;
  late InMemoryMaintenanceDocumentRepository maintenanceDocumentRepository;
  late DataExportService service;

  setUp(() {
    vehicleRepository = InMemoryVehicleRepository();
    fuelLogRepository = InMemoryFuelLogRepository();
    odometerLogRepository = InMemoryOdometerLogRepository();
    maintenanceHistoryRepository = InMemoryMaintenanceHistoryRepository();
    maintenanceScheduleRepository = InMemoryMaintenanceScheduleRepository(
      maintenanceHistoryRepository,
    );
    maintenanceDocumentRepository = InMemoryMaintenanceDocumentRepository();
    service = DataExportService(
      vehicleRepository: vehicleRepository,
      fuelLogRepository: fuelLogRepository,
      odometerLogRepository: odometerLogRepository,
      maintenanceHistoryRepository: maintenanceHistoryRepository,
      maintenanceScheduleRepository: maintenanceScheduleRepository,
      maintenanceDocumentRepository: maintenanceDocumentRepository,
    );
  });

  test(
    'JSON export includes vehicle records without document storage paths',
    () async {
      const vehicleId = 'test';
      await fuelLogRepository.create(
        FuelLogItemDto(
          id: 'fuel-1',
          vehicleId: vehicleId,
          date: DateTime.utc(2025, 1, 2),
          currentOdometerValue: 200100,
          amountOfLitres: 30,
          totalCost: 45,
          currency: 'EUR',
        ),
      );
      await odometerLogRepository.create(
        OdometerLogDto(
          id: 'odo-1',
          vehicleId: vehicleId,
          date: DateTime.utc(2025, 1, 3),
          odometerValue: 200200,
        ),
      );
      await maintenanceHistoryRepository.create(
        MaintenanceHistoryItemDto(
          id: 'maintenance-1',
          vehicleId: vehicleId,
          date: DateTime.utc(2025, 1, 4),
          note: 'Oil change',
          category: 'Service',
          cost: 125,
          currency: 'EUR',
          attachmentReferences: [
            'https://example.com/private/receipt.pdf?token=do-not-export',
            'https://example.com/?token=do-not-export',
          ],
        ),
      );
      await maintenanceScheduleRepository.create(
        const MaintenanceScheduleDto(
          id: 'schedule-1',
          vehicleId: vehicleId,
          scheduleType: 'insurance',
          category: 'Insurance',
          note: 'Renew policy',
          dueDate: null,
          dueOdometer: null,
          recurrenceDays: null,
          recurrenceMonths: 12,
          recurrenceOdometer: null,
          isActive: true,
          completedAt: null,
        ),
      );
      final uploadedDocument = await maintenanceDocumentRepository.upload(
        vehicleId: vehicleId,
        maintenanceHistoryId: 'maintenance-1',
        fileName: 'receipt.pdf',
        contentType: 'application/pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
      );

      final file = await service.export(
        format: DataExportFormat.json,
        now: DateTime.utc(2025, 2, 3),
      );
      final jsonText = utf8.decode(file.bytes);
      final export = jsonDecode(jsonText) as Map<String, dynamic>;
      final vehicles = export['vehicles'] as List<dynamic>;
      final vehicle = vehicles.single as Map<String, dynamic>;

      expect(file.fileName, 'roadworth-export-20250203.json');
      expect(export['format_version'], 1);
      expect((vehicle['fuel_logs'] as List).single['currency'], 'EUR');
      expect(
        (vehicle['odometer_logs'] as List).single['odometer_value'],
        200200,
      );
      expect(
        (vehicle['maintenance_history'] as List)
            .single['attachment_file_names'],
        ['receipt.pdf', 'attachment'],
      );
      expect(
        (vehicle['maintenance_schedules'] as List).single['recurrence_months'],
        12,
      );
      expect(
        (vehicle['maintenance_documents'] as List).single['file_name'],
        uploadedDocument.fileName,
      );
      expect(jsonText, isNot(contains(uploadedDocument.storagePath)));
      expect(jsonText, isNot(contains('do-not-export')));
      expect(jsonText, isNot(contains('example.com')));
    },
  );

  test(
    'CSV export handles multiple vehicles, escaping, and separate currencies',
    () async {
      await vehicleRepository.create(
        const VehicleDto(
          id: 'second',
          make: 'Toyota',
          model: 'Corolla',
          year: 2020,
          plate: 'BB456BB',
          vin: '9876543219876543',
          startingOdometer: 40000,
          nickname: '',
        ),
      );
      await maintenanceHistoryRepository.create(
        MaintenanceHistoryItemDto(
          id: 'maintenance-1',
          vehicleId: 'test',
          date: DateTime.utc(2025, 1, 4),
          note: 'Oil change, "full" service',
          category: 'Service',
          cost: 125,
          currency: 'EUR',
        ),
      );
      await fuelLogRepository.create(
        FuelLogItemDto(
          id: 'fuel-1',
          vehicleId: 'test',
          date: DateTime.utc(2025, 1, 2),
          currentOdometerValue: 200100,
          amountOfLitres: 30,
          totalCost: 45,
          currency: 'EUR',
        ),
      );
      await fuelLogRepository.create(
        FuelLogItemDto(
          id: 'fuel-2',
          vehicleId: 'test',
          date: DateTime.utc(2025, 1, 3),
          currentOdometerValue: 200200,
          amountOfLitres: 35,
          totalCost: 50,
          currency: 'USD',
        ),
      );
      await fuelLogRepository.create(
        FuelLogItemDto(
          id: 'fuel-3',
          vehicleId: 'second',
          date: DateTime.utc(2025, 1, 4),
          currentOdometerValue: 40100,
          amountOfLitres: 25,
          totalCost: 40,
          currency: 'GBP',
        ),
      );

      final file = await service.export(
        format: DataExportFormat.csv,
        now: DateTime.utc(2025, 2, 3),
      );
      final csv = utf8.decode(file.bytes);

      expect(file.fileName, 'roadworth-export-20250203.csv');
      expect(csv, contains('"Oil change, ""full"" service"'));
      expect(csv, contains('45.0,EUR'));
      expect(csv, contains('50.0,USD'));
      final records = _parseCsv(csv);
      final headers = records.first;
      final typeColumn = headers.indexOf('record_type');
      final vehicleColumn = headers.indexOf('vehicle_id');
      final currencyColumn = headers.indexOf('currency');
      expect(
        records.skip(1).where((row) => row[typeColumn] == 'vehicle'),
        hasLength(2),
      );
      expect(
        records
            .skip(1)
            .any(
              (row) =>
                  row[typeColumn] == 'fuel_log' &&
                  row[vehicleColumn] == 'second' &&
                  row[currencyColumn] == 'GBP',
            ),
        isTrue,
      );
      expect(
        records.skip(1).every((row) => row.length == records.first.length),
        isTrue,
      );
    },
  );

  test('empty account exports valid empty JSON and header-only CSV', () async {
    final emptyVehicleRepository = _EmptyVehicleRepository();
    final emptyService = DataExportService(
      vehicleRepository: emptyVehicleRepository,
      fuelLogRepository: fuelLogRepository,
      odometerLogRepository: odometerLogRepository,
      maintenanceHistoryRepository: maintenanceHistoryRepository,
      maintenanceScheduleRepository: maintenanceScheduleRepository,
      maintenanceDocumentRepository: maintenanceDocumentRepository,
    );

    final jsonFile = await emptyService.export(
      format: DataExportFormat.json,
      now: DateTime.utc(2025, 2, 3),
    );
    final csvFile = await emptyService.export(
      format: DataExportFormat.csv,
      now: DateTime.utc(2025, 2, 3),
    );

    expect(
      (jsonDecode(utf8.decode(jsonFile.bytes)) as Map)['vehicles'],
      isEmpty,
    );
    expect(_parseCsv(utf8.decode(csvFile.bytes)), hasLength(1));
  });
}

List<List<String>> _parseCsv(String csv) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var index = 0; index < csv.length; index++) {
    final character = csv[index];
    if (quoted) {
      if (character == '"' && index + 1 < csv.length && csv[index + 1] == '"') {
        cell.write('"');
        index++;
      } else if (character == '"') {
        quoted = false;
      } else {
        cell.write(character);
      }
    } else if (character == '"') {
      quoted = true;
    } else if (character == ',') {
      row.add(cell.toString());
      cell.clear();
    } else if (character == '\r' &&
        index + 1 < csv.length &&
        csv[index + 1] == '\n') {
      row.add(cell.toString());
      rows.add(row);
      row = [];
      cell.clear();
      index++;
    } else {
      cell.write(character);
    }
  }
  row.add(cell.toString());
  rows.add(row);
  return rows;
}

class _EmptyVehicleRepository implements VehicleRepository {
  @override
  Future<VehicleDto> create(VehicleDto item) => throw UnimplementedError();

  @override
  Future<void> delete(String id) => throw UnimplementedError();

  @override
  Future<List<VehicleDto>> getAll() async => [];

  @override
  Future<VehicleDto?> getById(String id) => throw UnimplementedError();

  @override
  Future<VehicleDto> update(String id, VehicleDto item) =>
      throw UnimplementedError();
}
