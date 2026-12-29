import 'package:car_management_app/providers/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('uses System by default and persists the selected mode', () async {
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    expect(container.read(themeModeProvider), ThemeMode.system);

    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(preferences.getString(themeModePreferenceKey), 'dark');

    final restoredContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        initialThemeModeProvider.overrideWithValue(
          themeModeFromPreference(
            preferences.getString(themeModePreferenceKey),
          ),
        ),
      ],
    );
    addTearDown(restoredContainer.dispose);

    expect(restoredContainer.read(themeModeProvider), ThemeMode.dark);
  });

  test('restores a saved mode and falls back for unknown values', () {
    expect(themeModeFromPreference('light'), ThemeMode.light);
    expect(themeModeFromPreference('dark'), ThemeMode.dark);
    expect(themeModeFromPreference('unknown'), ThemeMode.system);
    expect(themeModeFromPreference(null), ThemeMode.system);
  });
}
