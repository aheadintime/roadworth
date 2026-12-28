import 'package:dart_mappable/dart_mappable.dart';

part 'odometer_log_dto.mapper.dart';

@MappableClass()
class OdometerLogDto with OdometerLogDtoMappable {
  const OdometerLogDto({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.odometerValue,
  });

  final String id;
  final String vehicleId;
  final DateTime date;
  final int odometerValue;
}
