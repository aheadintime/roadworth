import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const themeModePreferenceKey = 'theme_mode';

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

ThemeMode themeModeFromPreference(String? value) => switch (value) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

class ThemeModeNotifier extends Notifier<ThemeMode> {
  SharedPreferences? _preferences;

  @override
  ThemeMode build() {
    _preferences = ref.watch(sharedPreferencesProvider);
    return ref.watch(initialThemeModeProvider);
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    final preferences = _preferences ?? await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      themeModePreferenceKey,
      themeMode.name,
    );
    if (!saved) {
      throw StateError('The theme preference could not be saved.');
    }

    _preferences = preferences;
    state = themeMode;
  }
}
