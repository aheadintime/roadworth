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

  testWidgets('onboarding remains usable on a compact viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: LocalizedTestApp(home: OnboardingScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your car, under control'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('onboarding-login')));
    await tester.tap(find.byKey(const ValueKey('onboarding-login')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
