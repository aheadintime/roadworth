import 'dart:typed_data';

import 'package:car_management_data/car_management_data.dart';

abstract interface class MaintenanceDocumentRepository {
  Future<List<MaintenanceDocumentItemDto>> getByVehicleId(String vehicleId);

  Future<List<MaintenanceDocumentItemDto>> getByMaintenanceHistoryId(
    String maintenanceHistoryId,
  );

  Future<MaintenanceDocumentItemDto> upload({
    required String vehicleId,
    required String maintenanceHistoryId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  });

  Future<Uri> createSignedUrl(
    String storagePath, {
    Duration expiresIn = const Duration(minutes: 10),
  });

  Future<void> delete(MaintenanceDocumentItemDto document);
}
