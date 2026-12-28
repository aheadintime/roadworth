import 'package:car_management_data/car_management_data.dart';

void main() {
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

  final json = vehicle.toJson();
  final decoded = VehicleDtoMapper.fromJson(json);

  print('Vehicle JSON: $json');
  print('Decoded vehicle: ${decoded.make} ${decoded.model}');
}
