# car_management_authentication

Backend-neutral authentication contracts for RoadWorth.

This pure Dart package defines the operations required by the app without
depending on Supabase or another authentication provider.

## Authentication contract

`AuthenticationRepository` supports:

- Checking whether an authenticated session exists.
- Logging in with a username and password.
- Registering with an email and password.
- Requesting a password reset for an email address.

## Usage

Implement the interface to connect an authentication provider:

```dart
import 'package:car_management_authentication/car_management_authentication.dart';

class ExampleAuthenticationRepository implements AuthenticationRepository {
  @override
  Future<bool> isAuthenticated() async => true;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {}

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> forgotPassword({required String email}) async {}
}
```

The complete runnable example is in
[`example/car_management_authentication_example.dart`](example/car_management_authentication_example.dart).

The Supabase implementation is provided by
[`car_management_supabase`](../car_management_supabase/).

## Development

```sh
dart pub get
dart analyze
dart test
```
