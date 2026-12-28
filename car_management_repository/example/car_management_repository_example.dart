import 'package:car_management_repository/car_management_repository.dart';

Future<void> main() async {
  final vehicles = InMemoryVehicleRepository();
  await vehicles.delete('test');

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

  await vehicles.create(vehicle);
  final storedVehicle = await vehicles.getById('vehicle-1');

  print('Stored vehicle: ${storedVehicle?.make} ${storedVehicle?.model}');
  await vehicles.delete('vehicle-1');
}
