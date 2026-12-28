import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_base_repository.dart';

class SupabaseOdometerLogRepository
    extends SupabaseBaseRepositoryForVehicle<OdometerLogDto>
    implements OdometerLogRepository {
  SupabaseOdometerLogRepository(
    SupabaseClient supabase, {
    super.tableName = 'odometer_logs',
  }) : super(
         supabase: supabase,
         idSelector: (item) => item.id,
         encodeRow: _encodeOdometerLog,
         decodeRow: _decodeOdometerLog,
       );

  static Map<String, dynamic> _encodeOdometerLog(OdometerLogDto item) => {
    'id': item.id,
    'vehicle_id': item.vehicleId,
    'date': item.date.toIso8601String(),
    'odometer_value': item.odometerValue,
  };

  static OdometerLogDto _decodeOdometerLog(Map<String, dynamic> row) =>
      OdometerLogDto(
        id: row['id'] as String,
        vehicleId: row['vehicle_id'] as String,
        date: DateTime.parse(row['date'] as String),
        odometerValue: (row['odometer_value'] as num).toInt(),
      );
}
