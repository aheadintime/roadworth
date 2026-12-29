import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/providers/app_locale_provider.dart';
import 'package:car_management_app/providers/theme_mode_provider.dart';
import 'package:car_management_app/screens/onboarding/onboarding.dart';
import 'package:car_management_app/screens/vehicle_list/vehicle_list.dart';
import 'package:car_management_app/theme/roadworth_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final initialThemeMode = themeModeFromPreference(
    preferences.getString(themeModePreferenceKey),
  );
  if (_supabaseUrl.isEmpty != _supabasePublishableKey.isEmpty) {
    throw StateError(
      'Set both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to configure Supabase.',
    );
  }
  if (_supabaseUrl.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabasePublishableKey,
    );
  }
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        initialThemeModeProvider.overrideWithValue(initialThemeMode),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'RoadWorth Car Management App',
      locale: ref.watch(appLocaleProvider),
      theme: RoadWorthTheme.light(),
      darkTheme: RoadWorthTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AuthenticationWrapper(),
    );
  }
}

class AuthenticationWrapper extends ConsumerWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatus = ref.watch(authStatusProvider);
    final l10n = AppLocalizations.of(context);
    return authStatus.when(
      data: (status) => switch (status) {
        AuthStatus.authenticated => const VehicleListScreen(),
        AuthStatus.unauthenticated => const OnboardingScreen(),
      },
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: Text(l10n.authenticationErrorTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$error', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => ref.invalidate(authStatusProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.tryAgain),
                ),
              ],
            ),
          ),
        ),
      ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
