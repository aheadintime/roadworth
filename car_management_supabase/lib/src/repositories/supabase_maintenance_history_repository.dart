import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_base_repository.dart';

class SupabaseMaintenanceHistoryRepository
    extends SupabaseBaseRepositoryForVehicle<MaintenanceHistoryItemDto>
    implements MaintenanceHistoryRepository {
  SupabaseMaintenanceHistoryRepository(
    SupabaseClient supabase, {
    super.tableName = 'maintenance_history',
  }) : super(
         supabase: supabase,
         idSelector: (item) => item.id,
         encodeRow: _encodeMaintenanceHistory,
         decodeRow: _decodeMaintenanceHistory,
       );

  static Map<String, dynamic> _encodeMaintenanceHistory(
    MaintenanceHistoryItemDto item,
  ) => {
    'id': item.id,
    'vehicle_id': item.vehicleId,
    'date': item.date.toIso8601String(),
    'note': item.note,
    'category': item.category,
    'cost': item.cost,
    'currency': item.currency,
    'attachment_references': item.attachmentReferences,
  };

  static MaintenanceHistoryItemDto _decodeMaintenanceHistory(
    Map<String, dynamic> row,
  ) => MaintenanceHistoryItemDto(
    id: row['id'] as String,
    vehicleId: row['vehicle_id'] as String,
    date: DateTime.parse(row['date'] as String),
    note: row['note'] as String,
    category: row['category'] as String,
    cost: (row['cost'] as num).toDouble(),
    currency: row['currency'] as String,
    attachmentReferences: List<String>.from(
      row['attachment_references'] as List,
    ),
  );
}
