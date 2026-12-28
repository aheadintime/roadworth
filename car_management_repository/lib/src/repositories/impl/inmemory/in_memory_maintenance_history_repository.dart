import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/src/repositories/impl/inmemory/in_memory_base_repository.dart';
import 'package:car_management_repository/src/repositories/maintenance_history_repository.dart';

class InMemoryMaintenanceHistoryRepository
    extends InMemoryBaseRepositoryForVehicle<MaintenanceHistoryItemDto, String>
    implements MaintenanceHistoryRepository {
  InMemoryMaintenanceHistoryRepository()
    : super(
        idSelector: (item) => item.id,
        vehicleIdSelector: (item) => item.vehicleId,
      );
}
