import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:car_management_app/services/vehicle_service.dart';
import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (ref) => SupabaseVehicleRepository(ref.watch(supabaseClientProvider)),
);

final fuelLogRepositoryProvider = Provider<FuelLogRepository>(
  (ref) => SupabaseFuelLogRepository(ref.watch(supabaseClientProvider)),
);

final maintenanceHistoryRepositoryProvider =
    Provider<MaintenanceHistoryRepository>(
      (ref) => SupabaseMaintenanceHistoryRepository(
        ref.watch(supabaseClientProvider),
      ),
    );

final odometerLogRepositoryProvider = Provider<OdometerLogRepository>(
  (ref) => SupabaseOdometerLogRepository(ref.watch(supabaseClientProvider)),
);

final vehicleServiceProvider = Provider<VehicleService>(
  (ref) => VehicleService(
    ref.watch(vehicleRepositoryProvider),
    ref.watch(fuelLogRepositoryProvider),
    ref.watch(maintenanceHistoryRepositoryProvider),
    ref.watch(odometerLogRepositoryProvider),
  ),
);

final vehicleListProvider = FutureProvider<List<Vehicle>>(
  (ref) => ref.watch(vehicleServiceProvider).getAll(),
);

final vehicleDetailProvider = FutureProvider.family<Vehicle?, String>(
  (ref, vehicleId) => ref.watch(vehicleServiceProvider).getById(vehicleId),
);

final fuelLogListProvider = FutureProvider.family<List<FuelLog>, String>((
  ref,
  vehicleId,
) async {
  final items = await ref
      .watch(fuelLogRepositoryProvider)
      .getByVehicleId(vehicleId);
  return items
      .map(
        (item) => FuelLog(
          id: item.id,
          vehicleId: item.vehicleId,
          date: item.date,
          currentOdometerValue: item.currentOdometerValue,
          amountOfLitres: item.amountOfLitres,
          totalCost: Money.fromNum(item.totalCost, isoCode: item.currency),
        ),
      )
      .toList();
});

final maintenanceHistoryListProvider =
    FutureProvider.family<List<MaintenanceHistory>, String>((
      ref,
      vehicleId,
    ) async {
      final items = await ref
          .watch(maintenanceHistoryRepositoryProvider)
          .getByVehicleId(vehicleId);
      return items
          .map(
            (item) => MaintenanceHistory(
              id: item.id,
              vehicleId: item.vehicleId,
              date: item.date,
              note: item.note,
              category: item.category,
              cost: Money.fromNum(item.cost, isoCode: item.currency),
              attachmentReferences: item.attachmentReferences,
            ),
          )
          .toList();
    });
