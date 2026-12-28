import 'dart:convert';

import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('maps authentication operations to Supabase Auth', () async {
    final requests = <http.Request>[];
    final supabase = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(
        authFlowType: AuthFlowType.implicit,
        autoRefreshToken: false,
      ),
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    );
    final repository = SupabaseAuthenticationRepository(supabase);

    try {
      expect(await repository.isAuthenticated(), isFalse);
      await repository.login(username: 'driver@example.com', password: 'pass');
      await repository.register(email: 'new@example.com', password: 'secret');
      await repository.forgotPassword(email: 'reset@example.com');
    } finally {
      await supabase.dispose();
    }

    expect(requests.map((request) => request.url.path), [
      '/auth/v1/token',
      '/auth/v1/signup',
      '/auth/v1/recover',
    ]);
    expect(requests[0].url.queryParameters['grant_type'], 'password');
    expect(
      jsonDecode(requests[0].body),
      containsPair('email', 'driver@example.com'),
    );
    expect(jsonDecode(requests[0].body), containsPair('password', 'pass'));
    expect(
      jsonDecode(requests[1].body),
      containsPair('email', 'new@example.com'),
    );
    expect(jsonDecode(requests[1].body), containsPair('password', 'secret'));
    expect(
      jsonDecode(requests[2].body),
      containsPair('email', 'reset@example.com'),
    );
  });

  test('allows Supabase authentication errors to propagate', () async {
    final supabase = SupabaseClient(
      'https://example.supabase.co',
      'test-key',
      authOptions: const AuthClientOptions(
        authFlowType: AuthFlowType.implicit,
        autoRefreshToken: false,
      ),
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'unauthorized',
            'error_description': 'Invalid credentials',
          }),
          401,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final repository = SupabaseAuthenticationRepository(supabase);

    try {
      await expectLater(
        repository.login(
          username: 'driver@example.com',
          password: 'wrong-password',
        ),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        repository.register(email: 'new@example.com', password: 'password'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        repository.forgotPassword(email: 'reset@example.com'),
        throwsA(isA<AuthException>()),
      );
    } finally {
      await supabase.dispose();
    }
  });
}
