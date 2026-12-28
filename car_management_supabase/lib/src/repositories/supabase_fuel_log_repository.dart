import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_base_repository.dart';

class SupabaseFuelLogRepository
    extends SupabaseBaseRepositoryForVehicle<FuelLogItemDto>
    implements FuelLogRepository {
  SupabaseFuelLogRepository(
    SupabaseClient supabase, {
    super.tableName = 'fuel_logs',
  }) : super(
         supabase: supabase,
         idSelector: (item) => item.id,
         encodeRow: _encodeFuelLog,
         decodeRow: _decodeFuelLog,
       );

  static Map<String, dynamic> _encodeFuelLog(FuelLogItemDto item) => {
    'id': item.id,
    'vehicle_id': item.vehicleId,
    'date': item.date.toIso8601String(),
    'current_odometer_value': item.currentOdometerValue,
    'amount_of_litres': item.amountOfLitres,
    'total_cost': item.totalCost,
    'currency': item.currency,
  };

  static FuelLogItemDto _decodeFuelLog(Map<String, dynamic> row) =>
      FuelLogItemDto(
        id: row['id'] as String,
        vehicleId: row['vehicle_id'] as String,
        date: DateTime.parse(row['date'] as String),
        currentOdometerValue: (row['current_odometer_value'] as num).toInt(),
        amountOfLitres: (row['amount_of_litres'] as num).toDouble(),
        totalCost: (row['total_cost'] as num).toDouble(),
        currency: row['currency'] as String,
      );
}
