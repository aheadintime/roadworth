import 'package:flutter/material.dart';

const _popularCurrencyCodes = [
  'EUR',
  'USD',
  'GBP',
  'JPY',
  'CHF',
  'CAD',
  'AUD',
  'CNY',
  'INR',
  'NZD',
  'SEK',
  'NOK',
  'DKK',
  'PLN',
  'BRL',
  'MXN',
  'SGD',
  'HKD',
  'ZAR',
];

class CurrencyDropdown extends StatelessWidget {
  const CurrencyDropdown({
    required this.value,
    required this.label,
    required this.onChanged,
    this.helperText,
    this.enabled = true,
    super.key,
  });

  final String value;
  final String label;
  final String? helperText;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final normalizedValue = value.trim().toUpperCase();
    final selectedCurrency = RegExp(r'^[A-Z]{3}$').hasMatch(normalizedValue)
        ? normalizedValue
        : 'USD';
    final currencies = [..._popularCurrencyCodes];
    if (!currencies.contains(selectedCurrency)) {
      currencies.add(selectedCurrency);
    }

    return DropdownButtonFormField<String>(
      initialValue: selectedCurrency,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      items: currencies
          .map(
            (currency) => DropdownMenuItem<String>(
              value: currency,
              child: Text(currency),
            ),
          )
          .toList(),
      onChanged: enabled ? onChanged : null,
    );
  }
}
