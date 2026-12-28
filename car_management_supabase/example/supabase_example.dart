import 'dart:developer' as developer;

import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://your-project.supabase.co',
    publishableKey: 'your-publishable-key',
  );

  final supabase = Supabase.instance.client;
  final vehicles = SupabaseVehicleRepository(supabase);
  final fuelLogs = SupabaseFuelLogRepository(supabase);
  final allVehicles = await vehicles.getAll();

  developer.log('Vehicles: ${allVehicles.length}');

  if (allVehicles.isNotEmpty) {
    final logs = await fuelLogs.getByVehicleId(allVehicles.first.id);
    developer.log(
      'Fuel logs for ${allVehicles.first.nickname}: ${logs.length}',
    );
  }
}
