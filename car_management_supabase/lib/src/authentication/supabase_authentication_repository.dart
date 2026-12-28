import 'package:car_management_authentication/car_management_authentication.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthenticationRepository implements AuthenticationRepository {
  const SupabaseAuthenticationRepository(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<bool> isAuthenticated() async {
    return _supabase.auth.currentSession != null;
  }

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    await _supabase.auth.signInWithPassword(
      email: username,
      password: password,
    );
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _supabase.auth.signUp(email: email, password: password);
  }

  @override
  Future<void> forgotPassword({required String email}) {
    return _supabase.auth.resetPasswordForEmail(email);
  }
}
