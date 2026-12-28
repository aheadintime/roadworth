import 'package:car_management_app/screens/onboarding/onboarding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  testWidgets('login button opens the login screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: LocalizedTestApp(home: OnboardingScreen())),
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-login')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('registration button opens the registration screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: LocalizedTestApp(home: OnboardingScreen())),
    );

    await tester.tap(find.byKey(const ValueKey('onboarding-registration')));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
  });
}
