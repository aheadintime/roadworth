import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/src/repositories/fuel_log_repository.dart';
import 'package:car_management_repository/src/repositories/impl/inmemory/in_memory_base_repository.dart';

class InMemoryFuelLogRepository
    extends InMemoryBaseRepositoryForVehicle<FuelLogItemDto, String>
    implements FuelLogRepository {
  InMemoryFuelLogRepository()
    : super(
        idSelector: (item) => item.id,
        vehicleIdSelector: (item) => item.vehicleId,
      );
}
