import 'package:car_management_data/car_management_data.dart';

import 'base_repository.dart';

abstract interface class MaintenanceScheduleRepository
    extends BaseRepositoryForVehicle<MaintenanceScheduleDto, String> {
  Future<void> complete({
    required String scheduleId,
    required DateTime completedAt,
    required int odometerValue,
    required double cost,
    required String currency,
    required String note,
  });
}
