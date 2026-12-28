import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'vehicleListProvider returns vehicles from the repository as models',
    () async {
      final repository = InMemoryVehicleRepository();
      await repository.delete('test');
      await repository.create(
        const VehicleDto(
          id: 'vehicle-1',
          make: 'Make',
          model: 'Model',
          year: 2024,
          plate: 'ABC123',
          vin: 'VIN123',
          startingOdometer: 100,
          nickname: 'Car',
        ),
      );
      final fuelLogRepository = InMemoryFuelLogRepository();
      final maintenanceHistoryRepository =
          InMemoryMaintenanceHistoryRepository();
      final odometerLogRepository = InMemoryOdometerLogRepository();
      final container = ProviderContainer(
        overrides: [
          vehicleRepositoryProvider.overrideWithValue(repository),
          fuelLogRepositoryProvider.overrideWithValue(fuelLogRepository),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            maintenanceHistoryRepository,
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            odometerLogRepository,
          ),
        ],
      );
      addTearDown(container.dispose);

      final vehicles = await container.read(vehicleListProvider.future);

      expect(vehicles, hasLength(1));
      expect(vehicles.single.id, 'vehicle-1');
      expect(vehicles.single.make, 'Make');
    },
  );

  test('uses Supabase repositories for vehicle data', () {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-anon-key',
    );
    addTearDown(client.dispose);

    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);

    expect(
      container.read(vehicleRepositoryProvider),
      isA<SupabaseVehicleRepository>(),
    );
    expect(
      container.read(fuelLogRepositoryProvider),
      isA<SupabaseFuelLogRepository>(),
    );
    expect(
      container.read(maintenanceHistoryRepositoryProvider),
      isA<SupabaseMaintenanceHistoryRepository>(),
    );
    expect(
      container.read(odometerLogRepositoryProvider),
      isA<SupabaseOdometerLogRepository>(),
    );
  });
}
