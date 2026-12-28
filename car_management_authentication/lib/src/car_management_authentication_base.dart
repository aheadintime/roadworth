/// Defines the authentication operations supported by the package.
abstract interface class AuthenticationRepository {
  /// Returns whether an authenticated session is currently available.
  Future<bool> isAuthenticated();

  /// Authenticates with a username and password.
  Future<void> login({required String username, required String password});

  /// Registers an account with an email and password.
  Future<void> register({required String email, required String password});

  /// Requests a password reset for [email].
  Future<void> forgotPassword({required String email});
}
