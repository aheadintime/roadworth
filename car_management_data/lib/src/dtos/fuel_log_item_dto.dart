import 'package:dart_mappable/dart_mappable.dart';

part 'fuel_log_item_dto.mapper.dart';

@MappableClass()
class FuelLogItemDto with FuelLogItemDtoMappable {
  const FuelLogItemDto({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.currentOdometerValue,
    required this.amountOfLitres,
    required this.totalCost,
    required this.currency,
  });

  final String id;
  final String vehicleId;
  final DateTime date;
  final int currentOdometerValue;
  final double amountOfLitres;
  final double totalCost;
  final String currency;
}