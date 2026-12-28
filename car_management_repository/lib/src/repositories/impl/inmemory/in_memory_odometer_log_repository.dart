import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/src/repositories/impl/inmemory/in_memory_base_repository.dart';
import 'package:car_management_repository/src/repositories/odometer_log_repository.dart';

class InMemoryOdometerLogRepository
    extends InMemoryBaseRepositoryForVehicle<OdometerLogDto, String>
    implements OdometerLogRepository {
  InMemoryOdometerLogRepository()
    : super(
        idSelector: (item) => item.id,
        vehicleIdSelector: (item) => item.vehicleId,
      );
}
