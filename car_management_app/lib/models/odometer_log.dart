class OdometerLog {
  const OdometerLog({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.odometerValue,
  });

  final String id;
  final String vehicleId;
  final DateTime date;
  final int odometerValue;
}
