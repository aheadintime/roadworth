# car_management_data

Shared Dart data transfer objects (DTOs) for RoadWorth.

The package provides serializable models for vehicles, fuel logs, odometer
logs, and maintenance history records. DTO fields use `dart_mappable`, including
generated map and JSON conversion support.

## DTOs

- `VehicleDto`
- `FuelLogItemDto`
- `OdometerLogDto`
- `MaintenanceHistoryItemDto`

## Usage

```dart
import 'package:car_management_data/car_management_data.dart';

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
```

The complete runnable example is in
[`example/car_management_data_example.dart`](example/car_management_data_example.dart).

## Development

```sh
dart pub get
dart run build_runner build --delete-conflicting-outputs
dart analyze
dart test
```
