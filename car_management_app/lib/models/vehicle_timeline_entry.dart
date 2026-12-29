import 'package:car_management_data/car_management_data.dart';

import 'fuel_log.dart';
import 'maintenance_history.dart';
import 'maintenance_schedule.dart';
import 'odometer_log.dart';
import 'vehicle.dart';

enum VehicleTimelineEntryType {
  fuel,
  odometer,
  maintenance,
  schedule,
  document,
}

sealed class VehicleTimelineEntry {
  const VehicleTimelineEntry({required this.date, required this.type});

  final DateTime date;
  final VehicleTimelineEntryType type;
}

final class FuelTimelineEntry extends VehicleTimelineEntry {
  FuelTimelineEntry(FuelLog log)
    : log = log,
      super(date: log.date, type: VehicleTimelineEntryType.fuel);

  final FuelLog log;
}

final class OdometerTimelineEntry extends VehicleTimelineEntry {
  OdometerTimelineEntry(OdometerLog log)
    : log = log,
      super(date: log.date, type: VehicleTimelineEntryType.odometer);

  final OdometerLog log;
}

final class MaintenanceTimelineEntry extends VehicleTimelineEntry {
  MaintenanceTimelineEntry(MaintenanceHistory record)
    : record = record,
      super(date: record.date, type: VehicleTimelineEntryType.maintenance);

  final MaintenanceHistory record;
}

final class ScheduleTimelineEntry extends VehicleTimelineEntry {
  ScheduleTimelineEntry({required this.schedule, required super.date})
    : super(type: VehicleTimelineEntryType.schedule);

  final MaintenanceSchedule schedule;
}

final class DocumentTimelineEntry extends VehicleTimelineEntry {
  DocumentTimelineEntry({
    required this.document,
    required this.maintenanceRecord,
  }) : super(date: document.createdAt, type: VehicleTimelineEntryType.document);

  final MaintenanceDocumentItemDto document;
  final MaintenanceHistory? maintenanceRecord;
}

List<VehicleTimelineEntry> buildVehicleTimeline({
  required Vehicle vehicle,
  required List<MaintenanceSchedule> schedules,
  required List<MaintenanceDocumentItemDto> documents,
}) {
  final entries = <VehicleTimelineEntry>[
    ...vehicle.fuelLogs.map(FuelTimelineEntry.new),
    ...vehicle.odometerLogs.map(OdometerTimelineEntry.new),
    ...vehicle.maintenanceHistory.map(MaintenanceTimelineEntry.new),
  ];
  final maintenanceRecords = {
    for (final record in vehicle.maintenanceHistory) record.id: record,
  };
  entries.addAll(
    documents.map(
      (document) => DocumentTimelineEntry(
        document: document,
        maintenanceRecord: maintenanceRecords[document.maintenanceHistoryId],
      ),
    ),
  );
  for (final schedule in schedules) {
    final date = schedule.completedAt ?? schedule.dueDate;
    if (date != null) {
      entries.add(ScheduleTimelineEntry(schedule: schedule, date: date));
    }
  }
  entries.sort((first, second) {
    final dateOrder = second.date.compareTo(first.date);
    if (dateOrder != 0) {
      return dateOrder;
    }
    return first.type.index.compareTo(second.type.index);
  });
  return List.unmodifiable(entries);
}
