import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/fuel_logs/fuel_log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../maintenance_history/maintenance_history.dart';
import '../widgets/vehicle_overview.dart';
import 'vehicle_timeline_tab.dart';

class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vehicle = ref.watch(vehicleDetailProvider(vehicleId));

    return vehicle.when(
      data: (item) => item == null
          ? Scaffold(
              appBar: AppBar(title: Text(l10n.vehicleDetails)),
              body: const _VehicleNotFound(),
            )
          : _VehicleDetails(vehicle: item),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: Text(l10n.vehicleDetails)),
        body: _VehicleDetailsError(
          error: error,
          onRetry: () => ref.invalidate(vehicleDetailProvider(vehicleId)),
        ),
      ),
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.vehicleDetails)),
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _VehicleDetails extends StatelessWidget {
  const _VehicleDetails({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final displayName = vehicle.nickname.trim().isEmpty
        ? '${vehicle.make} ${vehicle.model}'
        : vehicle.nickname;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(displayName),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.vehicleTab),
              Tab(text: l10n.fuelLogsTab),
              Tab(text: l10n.maintenanceTab),
              Tab(text: l10n.timelineTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            VehicleOverview(vehicle: vehicle),
            FuelLogTab(vehicleId: vehicle.id),
            MaintenanceHistoryTab(vehicleId: vehicle.id),
            VehicleTimelineTab(vehicleId: vehicle.id),
          ],
        ),
      ),
    );
  }
}

class _VehicleNotFound extends StatelessWidget {
  const _VehicleNotFound();

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(AppLocalizations.of(context).vehicleNotFound));
  }
}

class _VehicleDetailsError extends StatelessWidget {
  const _VehicleDetailsError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.couldNotLoadVehicleDetails),
            const SizedBox(height: 8),
            Text('$error', textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
