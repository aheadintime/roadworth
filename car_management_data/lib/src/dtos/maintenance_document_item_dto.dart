class MaintenanceDocumentItemDto {
  const MaintenanceDocumentItemDto({
    required this.id,
    required this.vehicleId,
    required this.maintenanceHistoryId,
    required this.storagePath,
    required this.fileName,
    required this.contentType,
    required this.fileSize,
    required this.createdAt,
  });

  final String id;
  final String vehicleId;
  final String maintenanceHistoryId;
  final String storagePath;
  final String fileName;
  final String contentType;
  final int fileSize;
  final DateTime createdAt;
}
