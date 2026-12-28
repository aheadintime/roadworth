import 'dart:convert';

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

void main() {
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

        expect(vehicle.startingOdometer, 12000);
        expect(fuelLog.vehicleId, 'vehicle-1');
        expect(fuelLog.amountOfLitres, 42.5);
        expect(fuelLog.date, DateTime.utc(2026, 1, 2, 3, 4, 5));
        expect(odometerLog.odometerValue, 12500);
        expect(maintenanceItem.attachmentReferences, ['receipt.pdf']);
        expect(requests.map((request) => request.url.pathSegments.last), [
          'vehicles',
          'fuel_logs',
          'odometer_logs',
          'maintenance_history',
        ]);
        for (final request in requests.skip(1)) {
          expect(request.url.queryParameters['vehicle_id'], 'eq.vehicle-1');
        }
      } finally {
        await supabase.dispose();
      }
    },
  );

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
  Object body, {
  int statusCode = 200,
}) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    request: request,
    headers: {'content-type': 'application/json'},
  );
}
