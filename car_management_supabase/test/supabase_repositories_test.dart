import 'dart:convert';
import 'dart:typed_data';

import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _vehicleRow = <String, dynamic>{
  'id': 'vehicle-1',
  'make': 'Honda',
  'model': 'Civic',
  'year': 2020,
  'plate': 'ABC123',
  'vin': 'VIN123',
  'starting_odometer': 12000,
  'nickname': 'Daily',
};

const _fuelLogRow = <String, dynamic>{
  'id': 'fuel-1',
  'vehicle_id': 'vehicle-1',
  'date': '2026-01-02T03:04:05.000Z',
  'current_odometer_value': 12500,
  'amount_of_litres': 42.5,
  'total_cost': 68.75,
  'currency': 'EUR',
};

const _odometerLogRow = <String, dynamic>{
  'id': 'odometer-1',
  'vehicle_id': 'vehicle-1',
  'date': '2026-01-02T03:04:05.000Z',
  'odometer_value': 12500,
};

const _maintenanceRow = <String, dynamic>{
  'id': 'maintenance-1',
  'vehicle_id': 'vehicle-1',
  'date': '2026-01-02T03:04:05.000Z',
  'note': 'Oil change',
  'category': 'service',
  'cost': 99.5,
  'currency': 'EUR',
  'attachment_references': ['receipt.pdf'],
};

const _maintenanceDocumentRow = <String, dynamic>{
  'id': 'document-1',
  'vehicle_id': 'vehicle-1',
  'maintenance_history_id': 'maintenance-1',
  'storage_path': 'user-1/vehicle-1/maintenance-1/document-1/receipt.pdf',
  'file_name': 'receipt.pdf',
  'content_type': 'application/pdf',
  'file_size': 2048,
  'created_at': '2026-01-03T03:04:05.000Z',
};

const _maintenanceScheduleRow = <String, dynamic>{
  'id': 'schedule-1',
  'vehicle_id': 'vehicle-1',
  'schedule_type': 'vehicle_tax',
  'category': 'Annual road tax',
  'note': '',
  'due_date': '2027-01-02T00:00:00.000Z',
  'due_odometer': null,
  'recurrence_days': null,
  'recurrence_months': 12,
  'recurrence_odometer': null,
  'is_active': true,
  'completed_at': null,
};

void main() {
  test('loads maintenance documents scoped to a vehicle', () async {
    late http.Request request;
    final supabase = _createClient((incoming) async {
      request = incoming;
      return _jsonResponse(incoming, [_maintenanceDocumentRow]);
    });

    try {
      final documents = await SupabaseMaintenanceDocumentRepository(supabase)
          .getByVehicleId('vehicle-1');

      expect(documents.single.id, 'document-1');
      expect(request.url.pathSegments.last, 'maintenance_documents');
      expect(request.url.queryParameters['vehicle_id'], 'eq.vehicle-1');
      expect(request.url.queryParameters['order'], 'created_at.desc.nullslast');
    } finally {
      await supabase.dispose();
    }
  });

  test(
    'validates document uploads and requires an authenticated user',
    () async {
      final supabase = _createClient((request) async {
        fail('A rejected document upload must not make an HTTP request.');
      });

      try {
        final repository = SupabaseMaintenanceDocumentRepository(supabase);
        await expectLater(
          repository.upload(
            vehicleId: 'vehicle-1',
            maintenanceHistoryId: 'maintenance-1',
            fileName: 'notes.txt',
            contentType: 'text/plain',
            bytes: Uint8List.fromList([1]),
          ),
          throwsArgumentError,
        );
        await expectLater(
          repository.upload(
            vehicleId: 'vehicle-1',
            maintenanceHistoryId: 'maintenance-1',
            fileName: 'receipt.pdf',
            contentType: 'application/pdf',
            bytes: Uint8List.fromList([1]),
          ),
          throwsStateError,
        );
      } finally {
        await supabase.dispose();
      }
    },
  );

  test(
    'decodes rows for each repository using Supabase column names',
    () async {
      final requests = <http.Request>[];
      final supabase = _createClient((request) async {
        requests.add(request);
        final table = request.url.pathSegments.last;
        final rows = {
          'vehicles': [_vehicleRow],
          'fuel_logs': [_fuelLogRow],
          'odometer_logs': [_odometerLogRow],
          'maintenance_history': [_maintenanceRow],
          'maintenance_documents': [_maintenanceDocumentRow],
          'maintenance_schedules': [_maintenanceScheduleRow],
        }[table]!;
        return _jsonResponse(request, rows);
      });

      try {
        final vehicle = (await SupabaseVehicleRepository(
          supabase,
        ).getAll()).single;
        final fuelLog = (await SupabaseFuelLogRepository(
          supabase,
        ).getByVehicleId('vehicle-1')).single;
        final odometerLog = (await SupabaseOdometerLogRepository(
          supabase,
        ).getByVehicleId('vehicle-1')).single;
        final maintenanceItem = (await SupabaseMaintenanceHistoryRepository(
          supabase,
        ).getByVehicleId('vehicle-1')).single;
        final maintenanceDocument =
            (await SupabaseMaintenanceDocumentRepository(supabase)
                    .getByMaintenanceHistoryId('maintenance-1'))
                .single;
        final schedule = (await SupabaseMaintenanceScheduleRepository(
          supabase,
        ).getByVehicleId('vehicle-1')).single;

        expect(vehicle.startingOdometer, 12000);
        expect(fuelLog.vehicleId, 'vehicle-1');
        expect(fuelLog.amountOfLitres, 42.5);
        expect(fuelLog.date, DateTime.utc(2026, 1, 2, 3, 4, 5));
        expect(odometerLog.odometerValue, 12500);
        expect(maintenanceItem.attachmentReferences, ['receipt.pdf']);
        expect(maintenanceDocument.fileName, 'receipt.pdf');
        expect(maintenanceDocument.storagePath, contains('document-1'));
        expect(maintenanceDocument.fileSize, 2048);
        expect(
          maintenanceDocument.createdAt,
          DateTime.utc(2026, 1, 3, 3, 4, 5),
        );
        expect(schedule.dueDate, DateTime.utc(2027, 1, 2));
        expect(schedule.scheduleType, 'vehicle_tax');
        expect(schedule.recurrenceMonths, 12);
        expect(schedule.dueOdometer, isNull);
        expect(schedule.recurrenceOdometer, isNull);
        expect(requests.map((request) => request.url.pathSegments.last), [
          'vehicles',
          'fuel_logs',
          'odometer_logs',
          'maintenance_history',
          'maintenance_documents',
          'maintenance_schedules',
        ]);
        for (final request in [
          requests[1],
          requests[2],
          requests[3],
          requests[5],
        ]) {
          expect(request.url.queryParameters['vehicle_id'], 'eq.vehicle-1');
        }
        expect(
          requests[4].url.queryParameters['maintenance_history_id'],
          'eq.maintenance-1',
        );
      } finally {
        await supabase.dispose();
      }
    },
  );

  test('uploads documents before inserting metadata', () async {
    final requests = <http.Request>[];
    final supabase = _createClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/auth/v1/user')) {
        return _jsonResponse(request, {
          'id': 'user-1',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'user@example.com',
          'app_metadata': <String, dynamic>{},
          'user_metadata': <String, dynamic>{},
          'created_at': '2026-01-01T00:00:00.000Z',
        });
      }
      if (request.url.path.contains(
        '/storage/v1/object/maintenance-documents/',
      )) {
        return _jsonResponse(request, {
          'Key': request.url.pathSegments.skip(4).join('/'),
        });
      }
      if (request.url.path.contains(
        '/storage/v1/object/sign/maintenance-documents/',
      )) {
        return _jsonResponse(request, {
          'signedURL':
              '/object/sign/maintenance-documents/receipt.pdf?token=test',
        });
      }
      if (request.url.path.endsWith('/rest/v1/maintenance_documents')) {
        if (request.method == 'DELETE') {
          return http.Response('', 204, request: request);
        }
        final row = jsonDecode(request.body) as Map<String, dynamic>;
        return _jsonResponse(request, {
          ...row,
          'created_at': '2026-01-03T03:04:05.000Z',
        }, statusCode: 201);
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith(
            '/storage/v1/object/maintenance-documents',
          )) {
        return _jsonResponse(request, []);
      }
      throw StateError('Unexpected HTTP request: ${request.url}');
    });

    try {
      await supabase.auth.setSession(
        'refresh-token',
        accessToken: _testAccessToken('user-1'),
      );
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      final document = await SupabaseMaintenanceDocumentRepository(supabase)
          .upload(
            vehicleId: 'vehicle-1',
            maintenanceHistoryId: 'maintenance-1',
            fileName: r'C:\private\receipt copy.pdf',
            contentType: 'application/pdf',
            bytes: bytes,
          );

      expect(document.fileName, 'receipt_copy.pdf');
      expect(document.fileSize, bytes.length);
      expect(
        document.storagePath,
        startsWith('user-1/vehicle-1/maintenance-1/'),
      );
      final storageRequest = requests.firstWhere(
        (request) => request.url.path.contains('/storage/v1/object/'),
      );
      expect(storageRequest.method, 'POST');
      expect(
        storageRequest.url.path,
        contains('/maintenance-documents/user-1/vehicle-1/maintenance-1/'),
      );
      final metadataRequest = requests.firstWhere(
        (request) =>
            request.url.path.endsWith('/rest/v1/maintenance_documents'),
      );
      expect(metadataRequest.method, 'POST');
      expect(
        jsonDecode(metadataRequest.body),
        containsPair('content_type', 'application/pdf'),
      );
      expect(
        requests.indexOf(storageRequest),
        lessThan(requests.indexOf(metadataRequest)),
      );
      final signedUrl = await SupabaseMaintenanceDocumentRepository(supabase)
          .createSignedUrl(document.storagePath);
      expect(signedUrl.host, 'example.supabase.co');
      final signedUrlRequest = requests.firstWhere(
        (request) => request.url.path.contains('/storage/v1/object/sign/'),
      );
      expect(jsonDecode(signedUrlRequest.body), {'expiresIn': 600});

      await SupabaseMaintenanceDocumentRepository(supabase).delete(document);
      expect(
        requests.where(
          (request) =>
              request.method == 'DELETE' &&
              request.url.path.endsWith(
                '/storage/v1/object/maintenance-documents',
              ),
        ),
        hasLength(1),
      );
    } finally {
      await supabase.dispose();
    }
  });

  test('removes uploaded objects when metadata insertion fails', () async {
    var cleanupAttempted = false;
    final supabase = _createClient((request) async {
      if (request.url.path.endsWith('/auth/v1/user')) {
        return _jsonResponse(request, {
          'id': 'user-1',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'user@example.com',
          'app_metadata': <String, dynamic>{},
          'user_metadata': <String, dynamic>{},
          'created_at': '2026-01-01T00:00:00.000Z',
        });
      }
      if (request.url.path.contains(
        '/storage/v1/object/maintenance-documents/',
      )) {
        return _jsonResponse(request, {'Key': 'maintenance-documents/upload'});
      }
      if (request.url.path.endsWith('/rest/v1/maintenance_documents')) {
        return _jsonResponse(request, {
          'message': 'metadata insertion failed',
          'code': '23503',
        }, statusCode: 409);
      }
      if (request.method == 'DELETE' &&
          request.url.path.endsWith(
            '/storage/v1/object/maintenance-documents',
          )) {
        cleanupAttempted = true;
        return _jsonResponse(request, []);
      }
      throw StateError('Unexpected HTTP request: ${request.url}');
    });

    try {
      await supabase.auth.setSession(
        'refresh-token',
        accessToken: _testAccessToken('user-1'),
      );
      await expectLater(
        SupabaseMaintenanceDocumentRepository(supabase).upload(
          vehicleId: 'vehicle-1',
          maintenanceHistoryId: 'missing-maintenance',
          fileName: 'receipt.pdf',
          contentType: 'application/pdf',
          bytes: Uint8List.fromList([1, 2, 3]),
        ),
        throwsA(isA<PostgrestException>()),
      );
      expect(cleanupAttempted, isTrue);
    } finally {
      await supabase.dispose();
    }
  });

  test('completes a maintenance schedule through its atomic RPC', () async {
    late http.Request request;
    final supabase = _createClient((incoming) async {
      request = incoming;
      return _jsonResponse(incoming, null);
    });

    try {
      await SupabaseMaintenanceScheduleRepository(supabase).complete(
        scheduleId: 'schedule-1',
        completedAt: DateTime.utc(2026, 12, 28, 12),
        odometerValue: 20000,
        cost: 85,
        currency: 'EUR',
        note: 'Synthetic oil',
      );

      expect(request.url.pathSegments.last, 'complete_maintenance_schedule');
      expect(jsonDecode(request.body), {
        'p_schedule_id': 'schedule-1',
        'p_completed_at': '2026-12-28T12:00:00.000Z',
        'p_odometer_value': 20000,
        'p_cost': 85,
        'p_currency': 'EUR',
        'p_note': 'Synthetic oil',
      });
    } finally {
      await supabase.dispose();
    }
  });

  test('encodes reminder type and calendar recurrence for schedules', () async {
    late http.Request request;
    final supabase = _createClient((incoming) async {
      request = incoming;
      return _jsonResponse(incoming, _maintenanceScheduleRow);
    });

    try {
      await SupabaseMaintenanceScheduleRepository(supabase).create(
        MaintenanceScheduleDto(
          id: 'schedule-1',
          vehicleId: 'vehicle-1',
          scheduleType: 'vehicle_tax',
          category: 'Annual road tax',
          note: '',
          dueDate: DateTime.utc(2027, 1, 2),
          dueOdometer: null,
          recurrenceDays: null,
          recurrenceMonths: 12,
          recurrenceOdometer: null,
          isActive: true,
          completedAt: null,
        ),
      );

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['schedule_type'], 'vehicle_tax');
      expect(body['recurrence_months'], 12);
      expect(body['recurrence_days'], isNull);
    } finally {
      await supabase.dispose();
    }
  });

  test('loads sent notifications with vehicle and schedule details', () async {
    late http.Request request;
    final supabase = _createClient((incoming) async {
      request = incoming;
      return _jsonResponse(incoming, [
        {
          'id': 'notification-1',
          'vehicle_id': 'vehicle-1',
          'notification_type': 'maintenance_due',
          'sent_at': '2026-01-03T03:04:05.000Z',
          'read_at': null,
          'vehicle': {'nickname': 'Daily', 'make': 'Honda', 'model': 'Civic'},
          'schedule': {'category': 'Oil change'},
        },
      ]);
    });

    try {
      final notification = (await SupabaseNotificationRepository(
        supabase,
      ).getSentNotifications()).single;

      expect(notification.id, 'notification-1');
      expect(notification.vehicleName, 'Daily');
      expect(notification.kind, NotificationKind.maintenanceDue);
      expect(notification.maintenanceCategory, 'Oil change');
      expect(notification.isUnread, isTrue);
      expect(request.url.pathSegments.last, 'notification_deliveries');
      expect(request.url.queryParameters['status'], 'eq.sent');
      expect(request.url.queryParameters['order'], 'sent_at.desc.nullslast');
      expect(
        request.url.queryParameters['select'],
        contains('notification_deliveries_vehicle_owner_fkey'),
      );
    } finally {
      await supabase.dispose();
    }
  });

  test('counts unread sent notifications', () async {
    late http.Request request;
    final supabase = _createClient((incoming) async {
      request = incoming;
      return _jsonResponse(incoming, [
        {'id': 'notification-1'},
        {'id': 'notification-2'},
      ]);
    });

    try {
      expect(
        await SupabaseNotificationRepository(supabase).getUnreadCount(),
        2,
      );
      expect(request.url.queryParameters['status'], 'eq.sent');
      expect(request.url.queryParameters['read_at'], 'is.null');
    } finally {
      await supabase.dispose();
    }
  });

  test('marks only an unread notification as read', () async {
    late http.Request request;
    final supabase = _createClient((incoming) async {
      request = incoming;
      return http.Response('', 204, request: incoming);
    });

    try {
      await SupabaseNotificationRepository(supabase)
          .markAsRead('notification-1');

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(request.method, 'PATCH');
      expect(DateTime.parse(body['read_at'] as String).isUtc, isTrue);
      expect(request.url.queryParameters['id'], 'eq.notification-1');
      expect(request.url.queryParameters['read_at'], 'is.null');
    } finally {
      await supabase.dispose();
    }
  });

  test('performs vehicle CRUD and validates update IDs', () async {
    final requests = <http.Request>[];
    var storedVehicle = Map<String, dynamic>.from(_vehicleRow);
    final supabase = _createClient((request) async {
      requests.add(request);
      switch (request.method) {
        case 'GET':
          return _jsonResponse(request, [storedVehicle]);
        case 'POST':
          storedVehicle = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse(request, storedVehicle, statusCode: 201);
        case 'PATCH':
          storedVehicle = {
            ...storedVehicle,
            ...(jsonDecode(request.body) as Map<String, dynamic>),
          };
          return _jsonResponse(request, storedVehicle);
        case 'DELETE':
          return http.Response('', 204, request: request);
        default:
          throw StateError('Unexpected HTTP method: ${request.method}');
      }
    });
    final repository = SupabaseVehicleRepository(supabase);
    const vehicle = VehicleDto(
      id: 'vehicle-1',
      make: 'Honda',
      model: 'Civic',
      year: 2020,
      plate: 'ABC123',
      vin: 'VIN123',
      startingOdometer: 12000,
      nickname: 'Daily',
    );

    try {
      expect(await repository.create(vehicle), vehicle);
      expect(await repository.getById('vehicle-1'), vehicle);
      expect(
        await repository.update(
          'vehicle-1',
          const VehicleDto(
            id: 'vehicle-1',
            make: 'Honda',
            model: 'Civic',
            year: 2020,
            plate: 'ABC123',
            vin: 'VIN123',
            startingOdometer: 12000,
            nickname: 'Updated',
          ),
        ),
        isA<VehicleDto>().having(
          (item) => item.nickname,
          'nickname',
          'Updated',
        ),
      );
      await expectLater(
        repository.update('other-id', vehicle),
        throwsArgumentError,
      );
      await repository.delete('vehicle-1');

      expect(
        jsonDecode(requests.first.body),
        containsPair('starting_odometer', 12000),
      );
      expect(requests[1].url.queryParameters['id'], 'eq.vehicle-1');
      expect(requests[2].url.queryParameters['id'], 'eq.vehicle-1');
      expect(requests.last.method, 'DELETE');
      expect(requests, hasLength(4));
    } finally {
      await supabase.dispose();
    }
  });
}

SupabaseClient _createClient(
  Future<http.Response> Function(http.Request request) handler,
) {
  return SupabaseClient(
    'https://example.supabase.co',
    'test-key',
    authOptions: const AuthClientOptions(
      authFlowType: AuthFlowType.implicit,
      autoRefreshToken: false,
    ),
    httpClient: MockClient(handler),
  );
}

http.Response _jsonResponse(
  http.Request request,
  Object? body, {
  int statusCode = 200,
}) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    request: request,
    headers: {'content-type': 'application/json'},
  );
}

String _testAccessToken(String userId) {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final header = base64Url
      .encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})))
      .replaceAll('=', '');
  final payload = base64Url
      .encode(
        utf8.encode(
          jsonEncode({
            'sub': userId,
            'aud': 'authenticated',
            'role': 'authenticated',
            'iat': now,
            'exp': now + 3600,
          }),
        ),
      )
      .replaceAll('=', '');
  return '$header.$payload.c2ln';
}
