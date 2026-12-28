import 'package:car_management_app/main.dart' as app;
import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/onboarding/onboarding.dart';
import 'package:car_management_app/screens/vehicle_list/vehicle_list.dart';
import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/localized_test_app.dart';

void main() {
  testWidgets('switches between onboarding and vehicles with auth status', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _UnauthenticatedAuthenticationRepository(),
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
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const LocalizedTestApp(home: app.AuthenticationWrapper()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);

    container.read(authStatusProvider.notifier).authenticate();
    await tester.pumpAndSettle();

    expect(find.byType(VehicleListScreen), findsOneWidget);

    container.read(authStatusProvider.notifier).unauthenticate();
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}

class _UnauthenticatedAuthenticationRepository
    implements AuthenticationRepository {
  @override
  Future<bool> isAuthenticated() async => false;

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
