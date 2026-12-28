import 'package:car_management_authentication/car_management_authentication.dart';

void main() async {
  AuthenticationRepository authentication = ExampleAuthenticationRepository();

  await authentication.register(
    email: 'driver@example.com',
    password: 'a-secure-password',
  );
  await authentication.login(
    username: 'driver@example.com',
    password: 'a-secure-password',
  );
  await authentication.forgotPassword(email: 'driver@example.com');

  print('Authenticated: ${await authentication.isAuthenticated()}');
}

class ExampleAuthenticationRepository implements AuthenticationRepository {
  bool authenticated = false;

  @override
  Future<bool> isAuthenticated() async => authenticated;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    authenticated = username.isNotEmpty && password.isNotEmpty;
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> forgotPassword({required String email}) async {}
}
