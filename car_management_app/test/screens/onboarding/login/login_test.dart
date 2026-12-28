import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/main.dart';
import 'package:car_management_app/screens/onboarding/login/login.dart';
import 'package:car_management_app/screens/onboarding/onboarding.dart';
import 'package:car_management_app/screens/vehicle_list/vehicle_list.dart';
import 'package:car_management_authentication/car_management_authentication.dart';
import 'package:car_management_repository/car_management_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/localized_test_app.dart';

void main() {
  testWidgets('submits credentials and updates auth status', (tester) async {
    final repository = _RecordingAuthenticationRepository();
    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const LocalizedTestApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('login-username')),
      'driver',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(repository.username, 'driver');
    expect(repository.password, 'password123');
    expect(
      await container.read(authStatusProvider.future),
      AuthStatus.authenticated,
    );
  });

  testWidgets('returns to the vehicle list after successful login', (
    tester,
  ) async {
    final authenticationRepository = _RecordingAuthenticationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(
            authenticationRepository,
          ),
          vehicleRepositoryProvider.overrideWithValue(
            InMemoryVehicleRepository(),
          ),
          fuelLogRepositoryProvider.overrideWithValue(
            InMemoryFuelLogRepository(),
          ),
          maintenanceHistoryRepositoryProvider.overrideWithValue(
            InMemoryMaintenanceHistoryRepository(),
          ),
          odometerLogRepositoryProvider.overrideWithValue(
            InMemoryOdometerLogRepository(),
          ),
        ],
        child: const LocalizedTestApp(home: AuthenticationWrapper()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('login-username')),
      'driver',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(VehicleListScreen), findsOneWidget);
  });

  testWidgets('shows an error when Supabase is not initialized', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: LocalizedTestApp(home: LoginScreen())),
    );

    await tester.enterText(
      find.byKey(const ValueKey('login-username')),
      'driver',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not sign in:'), findsOneWidget);
  });
}

class _RecordingAuthenticationRepository implements AuthenticationRepository {
  String? username;
  String? password;
  bool authenticated = false;

  @override
  Future<bool> isAuthenticated() async => authenticated;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    this.username = username;
    this.password = password;
    authenticated = true;
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> forgotPassword({required String email}) async {}
}
