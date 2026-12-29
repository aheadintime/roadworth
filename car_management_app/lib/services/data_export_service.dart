import 'dart:convert';
import 'dart:typed_data';

import 'package:car_management_repository/car_management_repository.dart';

enum DataExportFormat { json, csv }

class ExportFile {
  const ExportFile({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final String fileName;
  final String mimeType;
  final Uint8List bytes;
}

class DataExportService {
  const DataExportService({
    required this.vehicleRepository,
    required this.fuelLogRepository,
    required this.odometerLogRepository,
    required this.maintenanceHistoryRepository,
    required this.maintenanceScheduleRepository,
    required this.maintenanceDocumentRepository,
  });

  final VehicleRepository vehicleRepository;
  final FuelLogRepository fuelLogRepository;
  final OdometerLogRepository odometerLogRepository;
  final MaintenanceHistoryRepository maintenanceHistoryRepository;
  final MaintenanceScheduleRepository maintenanceScheduleRepository;
  final MaintenanceDocumentRepository maintenanceDocumentRepository;

  Future<ExportFile> export({
    required DataExportFormat format,
    required DateTime now,
  }) async {
    final vehicles = await vehicleRepository.getAll();
    final exportedVehicles = await Future.wait(vehicles.map(_loadVehicleData));
    final dateStamp = _dateStamp(now);

    return switch (format) {
      DataExportFormat.json => ExportFile(
        fileName: 'roadworth-export-$dateStamp.json',
        mimeType: 'application/json',
        bytes: Uint8List.fromList(
          utf8.encode(
            const JsonEncoder.withIndent('  ').convert({
              'format_version': 1,
              'exported_at': now.toUtc().toIso8601String(),
              'vehicles': exportedVehicles.map(_vehicleJson).toList(),
            }),
          ),
        ),
      ),
      DataExportFormat.csv => ExportFile(
        fileName: 'roadworth-export-$dateStamp.csv',
        mimeType: 'text/csv',
        bytes: Uint8List.fromList(utf8.encode(_toCsv(exportedVehicles))),
      ),
    };
  }

  Future<_VehicleExportData> _loadVehicleData(VehicleDto vehicle) async {
    final fuelLogsFuture = fuelLogRepository.getByVehicleId(vehicle.id);
    final odometerLogsFuture = odometerLogRepository.getByVehicleId(vehicle.id);
    final maintenanceHistoryFuture = maintenanceHistoryRepository
        .getByVehicleId(vehicle.id);
    final schedulesFuture = maintenanceScheduleRepository.getByVehicleId(
      vehicle.id,
    );
    final documentsFuture = maintenanceDocumentRepository.getByVehicleId(
      vehicle.id,
    );

    return _VehicleExportData(
      vehicle: vehicle,
      fuelLogs: await fuelLogsFuture,
      odometerLogs: await odometerLogsFuture,
      maintenanceHistory: await maintenanceHistoryFuture,
      schedules: await schedulesFuture,
      documents: await documentsFuture,
    );
  }

  Map<String, Object?> _vehicleJson(_VehicleExportData data) => {
    'id': data.vehicle.id,
    'make': data.vehicle.make,
    'model': data.vehicle.model,
    'year': data.vehicle.year,
    'plate': data.vehicle.plate,
    'vin': data.vehicle.vin,
    'nickname': data.vehicle.nickname,
    'starting_odometer': data.vehicle.startingOdometer,
    'fuel_logs': [
      for (final log in data.fuelLogs)
        {
          'id': log.id,
          'date': _date(log.date),
          'current_odometer_value': log.currentOdometerValue,
          'amount_of_litres': log.amountOfLitres,
          'total_cost': log.totalCost,
          'currency': log.currency,
        },
    ],
    'odometer_logs': [
      for (final log in data.odometerLogs)
        {
          'id': log.id,
          'date': _date(log.date),
          'odometer_value': log.odometerValue,
        },
    ],
    'maintenance_history': [
      for (final record in data.maintenanceHistory)
        {
          'id': record.id,
          'date': _date(record.date),
          'category': record.category,
          'note': record.note,
          'cost': record.cost,
          'currency': record.currency,
          'attachment_file_names': _attachmentNames(
            record.attachmentReferences,
          ),
        },
    ],
    'maintenance_schedules': [
      for (final schedule in data.schedules)
        {
          'id': schedule.id,
          'schedule_type': schedule.scheduleType,
          'category': schedule.category,
          'note': schedule.note,
          'due_date': _date(schedule.dueDate),
          'due_odometer': schedule.dueOdometer,
          'recurrence_days': schedule.recurrenceDays,
          'recurrence_months': schedule.recurrenceMonths,
          'recurrence_odometer': schedule.recurrenceOdometer,
          'is_active': schedule.isActive,
          'completed_at': _date(schedule.completedAt),
        },
    ],
    'maintenance_documents': [
      for (final document in data.documents)
        {
          'id': document.id,
          'maintenance_history_id': document.maintenanceHistoryId,
          'file_name': document.fileName,
          'content_type': document.contentType,
          'file_size_bytes': document.fileSize,
          'created_at': _date(document.createdAt),
        },
    ],
  };

  String _toCsv(List<_VehicleExportData> vehicles) {
    const columns = [
      'record_type',
      'vehicle_id',
      'make',
      'model',
      'year',
      'plate',
      'vin',
      'nickname',
      'starting_odometer',
      'date',
      'record_id',
      'category',
      'note',
      'odometer_value',
      'fuel_litres',
      'cost',
      'currency',
      'attachment_file_names',
      'schedule_type',
      'due_date',
      'due_odometer',
      'recurrence_days',
      'recurrence_months',
      'recurrence_odometer',
      'is_active',
      'completed_at',
      'document_file_name',
      'document_content_type',
      'document_size_bytes',
      'maintenance_history_id',
    ];
    final rows = <Map<String, Object?>>[];
    for (final data in vehicles) {
      final vehicle = data.vehicle;
      rows.add({
        'record_type': 'vehicle',
        'vehicle_id': vehicle.id,
        'make': vehicle.make,
        'model': vehicle.model,
        'year': vehicle.year,
        'plate': vehicle.plate,
        'vin': vehicle.vin,
        'nickname': vehicle.nickname,
        'starting_odometer': vehicle.startingOdometer,
      });
      for (final log in data.fuelLogs) {
        rows.add({
          'record_type': 'fuel_log',
          'vehicle_id': vehicle.id,
          'date': _date(log.date),
          'record_id': log.id,
          'odometer_value': log.currentOdometerValue,
          'fuel_litres': log.amountOfLitres,
          'cost': log.totalCost,
          'currency': log.currency,
        });
      }
      for (final log in data.odometerLogs) {
        rows.add({
          'record_type': 'odometer_log',
          'vehicle_id': vehicle.id,
          'date': _date(log.date),
          'record_id': log.id,
          'odometer_value': log.odometerValue,
        });
      }
      for (final record in data.maintenanceHistory) {
        rows.add({
          'record_type': 'maintenance_record',
          'vehicle_id': vehicle.id,
          'date': _date(record.date),
          'record_id': record.id,
          'category': record.category,
          'note': record.note,
          'cost': record.cost,
          'currency': record.currency,
          'attachment_file_names': _attachmentNames(record.attachmentReferences)
              .join('; '),
        });
      }
      for (final schedule in data.schedules) {
        rows.add({
          'record_type': 'maintenance_schedule',
          'vehicle_id': vehicle.id,
          'record_id': schedule.id,
          'category': schedule.category,
          'note': schedule.note,
          'schedule_type': schedule.scheduleType,
          'due_date': _date(schedule.dueDate),
          'due_odometer': schedule.dueOdometer,
          'recurrence_days': schedule.recurrenceDays,
          'recurrence_months': schedule.recurrenceMonths,
          'recurrence_odometer': schedule.recurrenceOdometer,
          'is_active': schedule.isActive,
          'completed_at': _date(schedule.completedAt),
        });
      }
      for (final document in data.documents) {
        rows.add({
          'record_type': 'maintenance_document',
          'vehicle_id': vehicle.id,
          'date': _date(document.createdAt),
          'record_id': document.id,
          'document_file_name': document.fileName,
          'document_content_type': document.contentType,
          'document_size_bytes': document.fileSize,
          'maintenance_history_id': document.maintenanceHistoryId,
        });
      }
    }

    final csvRows = [
      columns,
      for (final row in rows) [for (final column in columns) row[column]],
    ];
    return csvRows.map((row) => row.map(_csvCell).join(',')).join('\r\n');
  }

  static List<String> _attachmentNames(List<String> references) => [
    for (final reference in references) _fileNameFromReference(reference),
  ];

  static String _fileNameFromReference(String reference) {
    final uri = Uri.tryParse(reference);
    final path = uri != null && uri.hasScheme
        ? uri.path
        : reference.split(RegExp(r'[?#]')).first;
    final parts = path.split(RegExp(r'[/\\]')).where((part) => part.isNotEmpty);
    return parts.isEmpty ? 'attachment' : parts.last;
  }

  static String _csvCell(Object? value) {
    final text = value?.toString() ?? '';
    return text.contains(RegExp(r'[",\r\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  static String? _date(DateTime? date) => date?.toUtc().toIso8601String();

  static String _dateStamp(DateTime date) =>
      date.toUtc().toIso8601String().substring(0, 10).replaceAll('-', '');
}

class _VehicleExportData {
  const _VehicleExportData({
    required this.vehicle,
    required this.fuelLogs,
    required this.odometerLogs,
    required this.maintenanceHistory,
    required this.schedules,
    required this.documents,
  });

  final VehicleDto vehicle;
  final List<FuelLogItemDto> fuelLogs;
  final List<OdometerLogDto> odometerLogs;
  final List<MaintenanceHistoryItemDto> maintenanceHistory;
  final List<MaintenanceScheduleDto> schedules;
  final List<MaintenanceDocumentItemDto> documents;
}
