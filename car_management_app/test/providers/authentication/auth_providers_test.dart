import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('starts unauthenticated when there is no session', () async {
    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _FakeAuthenticationRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(authStatusProvider.future),
      AuthStatus.unauthenticated,
    );
  });

  test('restores authenticated status from an existing session', () async {
    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _FakeAuthenticationRepository(isAuthenticated: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(authStatusProvider.future),
      AuthStatus.authenticated,
    );
  });

  test('can transition between authenticated states', () async {
    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _FakeAuthenticationRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(authStatusProvider.future);
    final notifier = container.read(authStatusProvider.notifier);
    notifier.authenticate();
    expect(
      container.read(authStatusProvider).requireValue,
      AuthStatus.authenticated,
    );

    notifier.unauthenticate();
    expect(
      container.read(authStatusProvider).requireValue,
      AuthStatus.unauthenticated,
    );
  });

  test('creates the Supabase authentication repository from the client', () {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-anon-key',
    );
    addTearDown(client.dispose);

    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);

    expect(
      container.read(authenticationRepositoryProvider),
      isA<SupabaseAuthenticationRepository>(),
    );
  });
}

class _FakeAuthenticationRepository implements AuthenticationRepository {
  _FakeAuthenticationRepository({this._isAuthenticated = false});

  final bool _isAuthenticated;

  @override
  Future<bool> isAuthenticated() async => _isAuthenticated;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {}

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> forgotPassword({required String email}) async {}
}
