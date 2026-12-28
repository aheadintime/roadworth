import 'package:money2/money2.dart';

class FuelLog {
  const FuelLog({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.currentOdometerValue,
    required this.amountOfLitres,
    required this.totalCost,
  });

  final String id;
  final String vehicleId;
  final DateTime date;
  final int currentOdometerValue;
  final double amountOfLitres;
  final Money totalCost;
}
