import 'package:car_management_app/services/authentication_service.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_supabase/car_management_supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { authenticated, unauthenticated }

class AuthStatusNotifier extends AsyncNotifier<AuthStatus> {
  @override
  Future<AuthStatus> build() async {
    final isAuthenticated = await ref
        .watch(authenticationServiceProvider)
        .isAuthenticated();
    return isAuthenticated
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;
  }

  void authenticate() {
    state = const AsyncData(AuthStatus.authenticated);
  }

  void unauthenticate() {
    state = const AsyncData(AuthStatus.unauthenticated);
  }
}

final authStatusProvider =
    AsyncNotifierProvider<AuthStatusNotifier, AuthStatus>(
      AuthStatusNotifier.new,
    );

final authenticationRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => SupabaseAuthenticationRepository(ref.watch(supabaseClientProvider)),
);

final authenticationServiceProvider = Provider<AuthenticationService>(
  (ref) => AuthenticationService(ref.watch(authenticationRepositoryProvider)),
);
