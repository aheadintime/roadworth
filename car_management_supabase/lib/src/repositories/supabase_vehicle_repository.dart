import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_base_repository.dart';

class SupabaseVehicleRepository extends SupabaseBaseRepository<VehicleDto>
    implements VehicleRepository {
  SupabaseVehicleRepository(
    SupabaseClient supabase, {
    super.tableName = 'vehicles',
  }) : super(
         supabase: supabase,
         idSelector: (item) => item.id,
         encodeRow: _encodeVehicle,
         decodeRow: _decodeVehicle,
       );

  static Map<String, dynamic> _encodeVehicle(VehicleDto item) => {
    'id': item.id,
    'make': item.make,
    'model': item.model,
    'year': item.year,
    'plate': item.plate,
    'vin': item.vin,
    'starting_odometer': item.startingOdometer,
    'nickname': item.nickname,
  };

  static VehicleDto _decodeVehicle(Map<String, dynamic> row) => VehicleDto(
    id: row['id'] as String,
    make: row['make'] as String,
    model: row['model'] as String,
    year: (row['year'] as num).toInt(),
    plate: row['plate'] as String,
    vin: row['vin'] as String,
    startingOdometer: (row['starting_odometer'] as num).toInt(),
    nickname: row['nickname'] as String,
  );
}
