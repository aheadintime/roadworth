import 'package:dart_mappable/dart_mappable.dart';

part 'maintenance_history_item_dto.mapper.dart';

@MappableClass()
class MaintenanceHistoryItemDto with MaintenanceHistoryItemDtoMappable {
  const MaintenanceHistoryItemDto({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.note,
    required this.category,
    required this.cost,
    required this.currency,
    this.attachmentReferences = const [],
  });

  final String id;
  final String vehicleId;
  final DateTime date;
  final String note;
  final String category;
  final double cost;
  final String currency;
  final List<String> attachmentReferences;
}
