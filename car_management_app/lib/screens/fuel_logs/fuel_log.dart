import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/fuel_log.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/fuel_logs/fuel_log_creation_bottomsheet.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelLogTab extends ConsumerWidget {
  const FuelLogTab({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fuelLogs = ref.watch(fuelLogListProvider(vehicleId));

    return Stack(
      children: [
        fuelLogs.when(
          data: (items) => items.isEmpty
              ? const _EmptyFuelLogs()
              : _FuelLogList(fuelLogs: items),
          error: (error, stackTrace) => _FuelLogError(
            error: error,
            onRetry: () => ref.invalidate(fuelLogListProvider(vehicleId)),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) =>
                  FuelLogCreationBottomSheet(vehicleId: vehicleId),
            ),
            icon: const Icon(Icons.add),
            label: Text(l10n.addFuelLog),
          ),
        ),
      ],
    );
  }
}

class _FuelLogList extends StatelessWidget {
  const _FuelLogList({required this.fuelLogs});

  final List<FuelLog> fuelLogs;

  @override
  Widget build(BuildContext context) {
    return AppContent(
      maxWidth: 960,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 104),
        itemCount: fuelLogs.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _FuelLogCard(log: fuelLogs[index]),
      ),
    );
  }
}

class _FuelLogCard extends StatelessWidget {
  const _FuelLogCard({required this.log});

  final FuelLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(log.date.toLocal());

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.local_gas_station)),
        title: Text(l10n.fuelLogTitle(date, '${log.amountOfLitres}')),
        subtitle: Text(l10n.fuelLogOdometer(log.currentOdometerValue)),
        trailing: Text(log.totalCost.toString()),
      ),
    );
  }
}

class _EmptyFuelLogs extends StatelessWidget {
  const _EmptyFuelLogs();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_gas_station_outlined, size: 48),
            const SizedBox(height: 12),
            Text(l10n.noFuelLogsYet),
            const SizedBox(height: 4),
            Text(l10n.addFuelFillUpHint),
          ],
        ),
      ),
    );
  }
}

class _FuelLogError extends StatelessWidget {
  const _FuelLogError({required this.error, required this.onRetry});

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
            Text(l10n.couldNotLoadFuelLogs),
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
