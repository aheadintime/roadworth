import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_base_repository.dart';

class SupabaseMaintenanceScheduleRepository
    extends SupabaseBaseRepositoryForVehicle<MaintenanceScheduleDto>
    implements MaintenanceScheduleRepository {
  SupabaseMaintenanceScheduleRepository(SupabaseClient supabase)
    : _supabase = supabase,
      super(
        supabase: supabase,
        tableName: 'maintenance_schedules',
        idSelector: (item) => item.id,
        encodeRow: _encode,
        decodeRow: _decode,
      );

  final SupabaseClient _supabase;

  static Map<String, dynamic> _encode(MaintenanceScheduleDto item) => {
    'id': item.id,
    'vehicle_id': item.vehicleId,
    'schedule_type': item.scheduleType,
    'category': item.category,
    'note': item.note,
    'due_date': item.dueDate?.toIso8601String(),
    'due_odometer': item.dueOdometer,
    'recurrence_days': item.recurrenceDays,
    'recurrence_months': item.recurrenceMonths,
    'recurrence_odometer': item.recurrenceOdometer,
    'is_active': item.isActive,
    'completed_at': item.completedAt?.toIso8601String(),
  };

  static MaintenanceScheduleDto _decode(Map<String, dynamic> row) =>
      MaintenanceScheduleDto(
        id: row['id'] as String,
        vehicleId: row['vehicle_id'] as String,
        scheduleType: row['schedule_type'] as String? ?? 'maintenance',
        category: row['category'] as String,
        note: row['note'] as String,
        dueDate: row['due_date'] == null
            ? null
            : DateTime.parse(row['due_date'] as String),
        dueOdometer: row['due_odometer'] as int?,
        recurrenceDays: row['recurrence_days'] as int?,
        recurrenceMonths: row['recurrence_months'] as int?,
        recurrenceOdometer: row['recurrence_odometer'] as int?,
        isActive: row['is_active'] as bool,
        completedAt: row['completed_at'] == null
            ? null
            : DateTime.parse(row['completed_at'] as String),
      );

  @override
  Future<void> complete({
    required String scheduleId,
    required DateTime completedAt,
    required int odometerValue,
    required double cost,
    required String currency,
    required String note,
  }) async {
    await _supabase.rpc(
      'complete_maintenance_schedule',
      params: {
        'p_schedule_id': scheduleId,
        'p_completed_at': completedAt.toIso8601String(),
        'p_odometer_value': odometerValue,
        'p_cost': cost,
        'p_currency': currency,
        'p_note': note,
      },
    );
  }
}
