import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DefaultCurrencyNotifier extends Notifier<String> {
  @override
  String build() {
    final authStatus = ref.watch(authStatusProvider);
    if (!authStatus.hasValue || authStatus.value != AuthStatus.authenticated) {
      return 'USD';
    }

    final metadata = ref
        .watch(supabaseClientProvider)
        .auth
        .currentUser
        ?.userMetadata;
    final currency = metadata?['default_currency'];
    return currency is String && currency.isNotEmpty ? currency : 'USD';
  }

  Future<void> setDefaultCurrency(String currency) async {
    final normalizedCurrency = currency.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(normalizedCurrency)) {
      throw ArgumentError.value(
        currency,
        'currency',
        'Must be a 3-letter code',
      );
    }

    await ref
        .read(supabaseClientProvider)
        .auth
        .updateUser(
          UserAttributes(data: {'default_currency': normalizedCurrency}),
        );
    state = normalizedCurrency;
  }
}

final defaultCurrencyProvider =
    NotifierProvider<DefaultCurrencyNotifier, String>(
      DefaultCurrencyNotifier.new,
    );
