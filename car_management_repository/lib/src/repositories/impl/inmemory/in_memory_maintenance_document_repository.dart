import 'dart:typed_data';

import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_repository/src/repositories/maintenance_document_repository.dart';

class InMemoryMaintenanceDocumentRepository
    implements MaintenanceDocumentRepository {
  final Map<String, MaintenanceDocumentItemDto> _documents = {};
  int _nextId = 0;

  @override
  Future<List<MaintenanceDocumentItemDto>> getByVehicleId(
    String vehicleId,
  ) async {
    final documents =
        _documents.values
            .where((document) => document.vehicleId == vehicleId)
            .toList()
          ..sort(
            (first, second) => second.createdAt.compareTo(first.createdAt),
          );
    return List.unmodifiable(documents);
  }

  @override
  Future<List<MaintenanceDocumentItemDto>> getByMaintenanceHistoryId(
    String maintenanceHistoryId,
  ) async {
    final documents =
        _documents.values
            .where(
              (document) =>
                  document.maintenanceHistoryId == maintenanceHistoryId,
            )
            .toList()
          ..sort(
            (first, second) => second.createdAt.compareTo(first.createdAt),
          );
    return List.unmodifiable(documents);
  }

  @override
  Future<MaintenanceDocumentItemDto> upload({
    required String vehicleId,
    required String maintenanceHistoryId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    final id = 'memory-document-${_nextId++}';
    final document = MaintenanceDocumentItemDto(
      id: id,
      vehicleId: vehicleId,
      maintenanceHistoryId: maintenanceHistoryId,
      storagePath: '$vehicleId/$maintenanceHistoryId/$id/$fileName',
      fileName: fileName,
      contentType: contentType,
      fileSize: bytes.length,
      createdAt: DateTime.now(),
    );
    _documents[id] = document;
    return document;
  }

  @override
  Future<Uri> createSignedUrl(
    String storagePath, {
    Duration expiresIn = const Duration(minutes: 10),
  }) async {
    final exists = _documents.values.any(
      (document) => document.storagePath == storagePath,
    );
    if (!exists) {
      throw StateError('No document exists at $storagePath.');
    }
    return Uri.parse('memory://maintenance-documents/$storagePath');
  }

  @override
  Future<void> delete(MaintenanceDocumentItemDto document) async {
    _documents.remove(document.id);
  }
}
