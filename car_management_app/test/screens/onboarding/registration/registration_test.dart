import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/screens/onboarding/registration/registration.dart';
import 'package:car_management_authentication/car_management_authentication.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/localized_test_app.dart';

void main() {
  testWidgets('registers email and password without authenticating', (
    tester,
  ) async {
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
        child: const LocalizedTestApp(home: RegistrationScreen()),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'driver@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-token')),
      ' CarManagementDemo1! ',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-password')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-confirm-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pumpAndSettle();

    expect(repository.email, 'driver@example.com');
    expect(repository.password, 'password123');
    expect(find.text('Account created. You can now sign in.'), findsOneWidget);
    expect(
      await container.read(authStatusProvider.future),
      AuthStatus.unauthenticated,
    );
  });

  testWidgets('rejects a registration token outside the offline allowlist', (
    tester,
  ) async {
    final repository = _RecordingAuthenticationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(repository),
        ],
        child: const LocalizedTestApp(home: RegistrationScreen()),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'driver@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-token')),
      'not-allowed',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-password')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-confirm-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pumpAndSettle();

    expect(repository.email, isNull);
    expect(find.text('Invalid registration token.'), findsOneWidget);
  });

  testWidgets('does not register when password confirmation differs', (
    tester,
  ) async {
    final repository = _RecordingAuthenticationRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(repository),
        ],
        child: const LocalizedTestApp(home: RegistrationScreen()),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'driver@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-token')),
      'CarManagementDemo1!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-password')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-confirm-password')),
      'different-password',
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pumpAndSettle();

    expect(repository.email, isNull);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}

class _RecordingAuthenticationRepository implements AuthenticationRepository {
  String? email;
  String? password;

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
  }) async {
    this.email = email;
    this.password = password;
  }

  @override
  Future<void> forgotPassword({required String email}) async {}
}
