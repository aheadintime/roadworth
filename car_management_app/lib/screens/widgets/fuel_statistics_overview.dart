import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/screens/widgets/detail_row.dart';
import 'package:flutter/material.dart';

class FuelStatisticsOverview extends StatelessWidget {
  const new({
    super.key,
    required this.vehicle
  });

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fuelConsumptionPerKm = vehicle.fuelConsumptionPerKm;
    final kilometersPerLitre = vehicle.kilometersPerLitre;
    final fuelCostPerKm = vehicle.fuelCostPerKm;
    return Column(
      children: [
        Text(l10n.fuelStatistics, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              DetailRow(
                label: l10n.totalFuelUsed,
                value: l10n.litresValue(
                  vehicle.totalFuelUsage.toStringAsFixed(2),
                ),
              ),
              DetailRow(
                label: l10n.fuelConsumption,
                value: fuelConsumptionPerKm == null
                    ? l10n.notAvailable
                    : l10n.litresPerKilometerValue(
                        fuelConsumptionPerKm.toStringAsFixed(3),
                      ),
              ),
              DetailRow(
                label: l10n.fuelEfficiency,
                value: kilometersPerLitre == null
                    ? l10n.notAvailable
                    : l10n.kilometersPerLitreValue(
                        kilometersPerLitre.toStringAsFixed(1),
                      ),
              ),
              DetailRow(
                label: l10n.fuelCostPerKilometer,
                value: fuelCostPerKm?.toString() ?? l10n.notAvailable,
                showDivider: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
