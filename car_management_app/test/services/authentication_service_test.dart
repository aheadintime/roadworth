import 'package:car_management_app/services/authentication_service.dart';
import 'package:car_management_authentication/car_management_authentication.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('delegates authentication operations to its repository', () async {
    final repository = _RecordingAuthenticationRepository();
    final service = AuthenticationService(repository);

    await service.login(username: 'driver', password: 'secret');
    await service.register(email: 'driver@example.com', password: 'secret');
    await service.forgotPassword(email: 'driver@example.com');

    expect(await service.isAuthenticated(), isFalse);
    repository.authenticated = true;
    expect(await service.isAuthenticated(), isTrue);
    expect(repository.loginCredentials, ('driver', 'secret'));
    expect(repository.registrationCredentials, (
      'driver@example.com',
      'secret',
    ));
    expect(repository.resetEmail, 'driver@example.com');
  });
}

class _RecordingAuthenticationRepository implements AuthenticationRepository {
  (String, String)? loginCredentials;
  (String, String)? registrationCredentials;
  String? resetEmail;
  bool authenticated = false;

  @override
  Future<bool> isAuthenticated() async => authenticated;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    loginCredentials = (username, password);
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    registrationCredentials = (email, password);
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    resetEmail = email;
  }
}
