/// Support for doing something awesome.
///
/// More dartdocs go here.
library;

export 'package:car_management_data/car_management_data.dart';

export 'src/repositories/base_repository.dart';
export 'src/repositories/fuel_log_repository.dart';
export 'src/repositories/maintenance_history_repository.dart';
export 'src/repositories/maintenance_document_repository.dart';
export 'src/repositories/maintenance_schedule_repository.dart';
export 'src/repositories/notification_repository.dart';
export 'src/repositories/odometer_log_repository.dart';
export 'src/repositories/vehicle_repository.dart';

export 'src/repositories/impl/inmemory/in_memory_base_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_fuel_log_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_maintenance_history_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_maintenance_document_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_maintenance_schedule_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_notification_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_odometer_log_repository.dart';
export 'src/repositories/impl/inmemory/in_memory_vehicle_repository.dart';
