# car_management_repository

Repository interfaces and in-memory implementations for RoadWorth.

The package defines backend-independent CRUD contracts and exports the DTOs
from `car_management_data`.

## Repositories

- `VehicleRepository`
- `FuelLogRepository`
- `OdometerLogRepository`
- `MaintenanceHistoryRepository`

Vehicle-linked repositories also expose `getByVehicleId`.

## In-memory implementations

Use the in-memory implementations for development, examples, and tests:

- `InMemoryVehicleRepository`
- `InMemoryFuelLogRepository`
- `InMemoryOdometerLogRepository`
- `InMemoryMaintenanceHistoryRepository`

```dart
import 'package:car_management_repository/car_management_repository.dart';

final vehicles = InMemoryVehicleRepository();
final vehicle = await vehicles.getById('test');

final fuelLogs = InMemoryFuelLogRepository();
final logs = await fuelLogs.getByVehicleId(vehicle!.id);
```

The in-memory repositories enforce unique IDs, reject mismatched update IDs,
and return unmodifiable lists.

The complete runnable example is in
[`example/car_management_repository_example.dart`](example/car_management_repository_example.dart).

## Development

```sh
dart pub get
dart analyze
dart test
```
