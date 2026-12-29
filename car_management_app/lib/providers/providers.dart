import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:car_management_app/services/vehicle_service.dart';
import 'package:car_management_app/services/data_export_service.dart';
import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/models/maintenance_schedule.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/models/vehicle_timeline_entry.dart';
import 'package:car_management_app/services/web_push/web_push_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final webPushServiceProvider = Provider<WebPushService>(
  (ref) => const WebPushService(),
);

final webPushSubscriptionProvider = FutureProvider<Map<String, dynamic>?>((
  ref,
) async {
  final service = ref.watch(webPushServiceProvider);
  if (!service.isSupported) {
    return null;
  }
  return service.getSubscription();
});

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

final maintenanceDocumentRepositoryProvider =
    Provider<MaintenanceDocumentRepository>(
      (ref) => SupabaseMaintenanceDocumentRepository(
        ref.watch(supabaseClientProvider),
      ),
    );

final maintenanceDocumentListProvider =
    FutureProvider.family<List<MaintenanceDocumentItemDto>, String>(
      (ref, maintenanceHistoryId) => ref
          .watch(maintenanceDocumentRepositoryProvider)
          .getByMaintenanceHistoryId(maintenanceHistoryId),
    );

final maintenanceScheduleRepositoryProvider =
    Provider<MaintenanceScheduleRepository>(
      (ref) => SupabaseMaintenanceScheduleRepository(
        ref.watch(supabaseClientProvider),
      ),
    );

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => SupabaseNotificationRepository(ref.watch(supabaseClientProvider)),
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

final dataExportServiceProvider = Provider<DataExportService>(
  (ref) => DataExportService(
    vehicleRepository: ref.watch(vehicleRepositoryProvider),
    fuelLogRepository: ref.watch(fuelLogRepositoryProvider),
    odometerLogRepository: ref.watch(odometerLogRepositoryProvider),
    maintenanceHistoryRepository: ref.watch(
      maintenanceHistoryRepositoryProvider,
    ),
    maintenanceScheduleRepository: ref.watch(
      maintenanceScheduleRepositoryProvider,
    ),
    maintenanceDocumentRepository: ref.watch(
      maintenanceDocumentRepositoryProvider,
    ),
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

final maintenanceScheduleListProvider =
    FutureProvider.family<List<MaintenanceSchedule>, String>((
      ref,
      vehicleId,
    ) async {
      final items = await ref
          .watch(maintenanceScheduleRepositoryProvider)
          .getByVehicleId(vehicleId);
      return items
          .map(
            (item) => MaintenanceSchedule(
              id: item.id,
              vehicleId: item.vehicleId,
              scheduleType: ScheduleType.fromValue(item.scheduleType),
              category: item.category,
              note: item.note,
              dueDate: item.dueDate,
              dueOdometer: item.dueOdometer,
              recurrenceDays: item.recurrenceDays,
              recurrenceMonths: item.recurrenceMonths,
              recurrenceOdometer: item.recurrenceOdometer,
              isActive: item.isActive,
              completedAt: item.completedAt,
            ),
          )
          .toList();
    });

final vehicleTimelineProvider =
    FutureProvider.family<List<VehicleTimelineEntry>, String>((
          ref,
          vehicleId,
    ) async {
          final vehicleFuture = ref.watch(vehicleDetailProvider(vehicleId).future);
          final schedulesFuture = ref.watch(
            maintenanceScheduleListProvider(vehicleId).future,
          );
          final documentsFuture = ref
              .watch(maintenanceDocumentRepositoryProvider)
              .getByVehicleId(vehicleId);
          final vehicle = await vehicleFuture;
          if (vehicle == null) {
            return const [];
          }
          final schedules = await schedulesFuture;
          final documents = await documentsFuture;
          return buildVehicleTimeline(
            vehicle: vehicle,
            schedules: schedules,
            documents: documents,
          );
    });

final allMaintenanceSchedulesProvider =
    FutureProvider<List<MaintenanceSchedule>>((ref) async {
          final items = await ref
              .watch(maintenanceScheduleRepositoryProvider)
              .getAll();
          return items
              .map(
                (item) => MaintenanceSchedule(
                  id: item.id,
                  vehicleId: item.vehicleId,
                  scheduleType: ScheduleType.fromValue(item.scheduleType),
                  category: item.category,
                  note: item.note,
                  dueDate: item.dueDate,
                  dueOdometer: item.dueOdometer,
                  recurrenceDays: item.recurrenceDays,
                  recurrenceMonths: item.recurrenceMonths,
                  recurrenceOdometer: item.recurrenceOdometer,
                  isActive: item.isActive,
                  completedAt: item.completedAt,
                ),
              )
              .toList();
    });

final notificationListProvider = FutureProvider<List<NotificationDeliveryDto>>(
  (ref) => ref.watch(notificationRepositoryProvider).getSentNotifications(),
);

final unreadNotificationCountProvider = FutureProvider<int>(
  (ref) => ref.watch(notificationRepositoryProvider).getUnreadCount(),
);
