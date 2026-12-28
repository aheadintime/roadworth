import 'package:dart_mappable/dart_mappable.dart';

part 'vehicle_dto.mapper.dart';

@MappableClass()
class VehicleDto with VehicleDtoMappable {
  const VehicleDto({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.plate,
    required this.vin,
    required this.startingOdometer,
    required this.nickname,
  });

  final String id;
  final String make;
  final String model;
  final int year;
  final String plate;
  final String vin;
  final int startingOdometer;
  final String nickname;
}