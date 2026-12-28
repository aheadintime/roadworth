import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/src/repositories/impl/inmemory/in_memory_base_repository.dart';
import 'package:car_management_repository/src/repositories/vehicle_repository.dart';

class InMemoryVehicleRepository
    extends InMemoryBaseRepository<VehicleDto, String>
    implements VehicleRepository {
  InMemoryVehicleRepository() : super(idSelector: (item) => item.id) {
    create(VehicleDto(id: 'test', make: 'Honda', model: 'Civic', year: 1999, plate: 'AA123AA', vin: '1234567891234567', startingOdometer: 200000, nickname: 'comet'));
  }
}
