import 'package:car_management_authentication/car_management_authentication.dart';
import 'package:test/test.dart';

void main() {
  test(
    'authentication repository contract delegates every operation',
    () async {
      final repository = _RecordingAuthenticationRepository();

      expect(await repository.isAuthenticated(), isFalse);
      await repository.login(
        username: 'driver@example.com',
        password: 'secret',
      );
      await repository.register(
        email: 'new@example.com',
        password: 'new-password',
      );
      await repository.forgotPassword(email: 'reset@example.com');
      repository.authenticated = true;

      expect(await repository.isAuthenticated(), isTrue);
      expect(repository.loginCredentials, ('driver@example.com', 'secret'));
      expect(repository.registrationCredentials, (
        'new@example.com',
        'new-password',
      ));
      expect(repository.resetEmail, 'reset@example.com');
    },
  );
}

class _RecordingAuthenticationRepository implements AuthenticationRepository {
  bool authenticated = false;
  (String, String)? loginCredentials;
  (String, String)? registrationCredentials;
  String? resetEmail;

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
