import 'package:car_management_authentication/car_management_authentication.dart';

class AuthenticationService {
  const AuthenticationService(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<bool> isAuthenticated() {
    return _authenticationRepository.isAuthenticated();
  }

  Future<void> login({required String username, required String password}) {
    return _authenticationRepository.login(
      username: username,
      password: password,
    );
  }

  Future<void> register({required String email, required String password}) {
    return _authenticationRepository.register(email: email, password: password);
  }

  Future<void> forgotPassword({required String email}) {
    return _authenticationRepository.forgotPassword(email: email);
  }
}
