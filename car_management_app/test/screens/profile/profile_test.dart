import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/screens/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_test_app.dart';

void main() {
  testWidgets('changes the app language from the profile', (tester) async {
    final currencyNotifier = _FakeDefaultCurrencyNotifier();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultCurrencyProvider.overrideWith(() => currencyNotifier),
        ],
        child: const LocalizedTestApp(home: ProfileScreen()),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('profile-app-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italiano').last);
    await tester.pumpAndSettle();

    expect(find.text('Profilo'), findsOneWidget);
    expect(find.text("Lingua dell'app"), findsOneWidget);
  });

  testWidgets('saves the default currency and explains account deletion', (
    tester,
  ) async {
    final currencyNotifier = _FakeDefaultCurrencyNotifier();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultCurrencyProvider.overrideWith(() => currencyNotifier),
        ],
        child: const LocalizedTestApp(home: ProfileScreen()),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    final currencyDropdown = tester.widget<DropdownButton<String>>(
      find.descendant(
        of: find.byKey(const ValueKey('profile-default-currency')),
        matching: find.byType(DropdownButton<String>),
      ),
    );
    expect(currencyDropdown.value, 'USD');
    expect(currencyDropdown.items!.map((item) => item.value).take(3).toList(), [
      'EUR',
      'USD',
      'GBP',
    ]);

    await tester.tap(find.byKey(const ValueKey('profile-default-currency')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EUR').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-save-currency')));
    await tester.pumpAndSettle();

    expect(currencyNotifier.savedCurrency, 'EUR');
    expect(find.text('Default currency saved.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-delete-account')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete account'),
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('No account data will be deleted.'),
      findsOneWidget,
    );
  });
}

class _FakeDefaultCurrencyNotifier extends DefaultCurrencyNotifier {
  String? savedCurrency;

  @override
  String build() => 'USD';

  @override
  Future<void> setDefaultCurrency(String currency) async {
    savedCurrency = currency.trim().toUpperCase();
    state = savedCurrency!;
  }
}
