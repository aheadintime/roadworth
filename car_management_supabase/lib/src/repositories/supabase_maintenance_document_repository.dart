import 'dart:math';
import 'dart:typed_data';

import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseMaintenanceDocumentRepository
    implements MaintenanceDocumentRepository {
  SupabaseMaintenanceDocumentRepository(
    this.supabase, {
    this.bucketName = 'maintenance-documents',
  });

  static const _maximumFileSize = 50 * 1024 * 1024;
  static const _supportedContentTypes = {
    'application/pdf',
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  final SupabaseClient supabase;
  final String bucketName;

  @override
  Future<List<MaintenanceDocumentItemDto>> getByVehicleId(
    String vehicleId,
  ) async {
    final rows = await supabase
        .from('maintenance_documents')
        .select()
        .eq('vehicle_id', vehicleId)
        .order('created_at', ascending: false);
    return List.unmodifiable(rows.map(_decodeRow));
  }

  @override
  Future<List<MaintenanceDocumentItemDto>> getByMaintenanceHistoryId(
    String maintenanceHistoryId,
  ) async {
    final rows = await supabase
        .from('maintenance_documents')
        .select()
        .eq('maintenance_history_id', maintenanceHistoryId)
        .order('created_at', ascending: false);
    return List.unmodifiable(rows.map(_decodeRow));
  }

  @override
  Future<MaintenanceDocumentItemDto> upload({
    required String vehicleId,
    required String maintenanceHistoryId,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    if (!_supportedContentTypes.contains(contentType)) {
      throw ArgumentError.value(
        contentType,
        'contentType',
        'Unsupported file type.',
      );
    }
    if (bytes.isEmpty || bytes.length > _maximumFileSize) {
      throw ArgumentError.value(
        bytes.length,
        'bytes',
        'File size must be between 1 byte and $_maximumFileSize bytes.',
      );
    }
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError(
        'An authenticated user is required to upload a document.',
      );
    }

    final id = _newDocumentId();
    final safeFileName = _safeFileName(fileName);
    final storagePath = [
      userId,
      Uri.encodeComponent(vehicleId),
      Uri.encodeComponent(maintenanceHistoryId),
      id,
      safeFileName,
    ].join('/');

    await supabase.storage
        .from(bucketName)
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );

    try {
      final row = await supabase
          .from('maintenance_documents')
          .insert({
            'id': id,
            'vehicle_id': vehicleId,
            'maintenance_history_id': maintenanceHistoryId,
            'storage_path': storagePath,
            'file_name': safeFileName,
            'content_type': contentType,
            'file_size': bytes.length,
          })
          .select()
          .single();
      return _decodeRow(row);
    } catch (error) {
      try {
        await supabase.storage.from(bucketName).remove([storagePath]);
      } catch (cleanupError) {
        throw StateError(
          'Could not save document metadata ($error) or remove the uploaded '
          'file ($cleanupError).',
        );
      }
      rethrow;
    }
  }

  @override
  Future<Uri> createSignedUrl(
    String storagePath, {
    Duration expiresIn = const Duration(minutes: 10),
  }) async {
    final url = await supabase.storage
        .from(bucketName)
        .createSignedUrl(storagePath, expiresIn.inSeconds);
    return Uri.parse(url);
  }

  @override
  Future<void> delete(MaintenanceDocumentItemDto document) async {
    await supabase.storage.from(bucketName).remove([document.storagePath]);
    await supabase.from('maintenance_documents').delete().eq('id', document.id);
  }

  static MaintenanceDocumentItemDto _decodeRow(Map<String, dynamic> row) =>
      MaintenanceDocumentItemDto(
        id: row['id'] as String,
        vehicleId: row['vehicle_id'] as String,
        maintenanceHistoryId: row['maintenance_history_id'] as String,
        storagePath: row['storage_path'] as String,
        fileName: row['file_name'] as String,
        contentType: row['content_type'] as String,
        fileSize: (row['file_size'] as num).toInt(),
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static String _newDocumentId() {
    final nonce = Random.secure().nextInt(0x7fffffff);
    return '${DateTime.now().microsecondsSinceEpoch}-$nonce';
  }

  static String _safeFileName(String fileName) {
    final name = fileName.split(RegExp(r'[/\\]')).last;
    final safeName = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return safeName.isEmpty ? 'document' : safeName;
  }
}
