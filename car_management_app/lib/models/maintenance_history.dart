import 'package:money2/money2.dart';

class MaintenanceHistory {
  const MaintenanceHistory({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.note,
    required this.category,
    required this.cost,
    this.attachmentReferences = const [],
  });

  final String id;
  final String vehicleId;
  final DateTime date;
  final String note;
  final String category;
  final Money cost;
  final List<String> attachmentReferences;
}
