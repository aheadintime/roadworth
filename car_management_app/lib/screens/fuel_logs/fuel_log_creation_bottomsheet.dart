import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/screens/widgets/currency_dropdown.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';

class FuelLogCreationBottomSheet extends ConsumerStatefulWidget {
  const FuelLogCreationBottomSheet({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  ConsumerState<FuelLogCreationBottomSheet> createState() =>
      _FuelLogCreationBottomSheetState();
}

class _FuelLogCreationBottomSheetState
    extends ConsumerState<FuelLogCreationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _odometerController = TextEditingController();
  final _litresController = TextEditingController();
  final _costController = TextEditingController();
  String _currency = 'USD';
  DateTime _date = DateTime.now();
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _currency = ref.read(defaultCurrencyProvider).toUpperCase();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    _litresController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _date = date);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      final currency = _currency;
      final totalCost = Money.fromNum(
        double.parse(_costController.text.trim().replaceAll(',', '.')),
        isoCode: currency,
      );
      final item = FuelLogItemDto(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        vehicleId: widget.vehicleId,
        date: _date,
        currentOdometerValue: int.parse(_odometerController.text.trim()),
        amountOfLitres: double.parse(
          _litresController.text.trim().replaceAll(',', '.'),
        ),
        totalCost: totalCost.toDouble(),
        currency: currency,
      );
      await ref.read(fuelLogRepositoryProvider).create(item);
      ref.invalidate(fuelLogListProvider(widget.vehicleId));
      ref.invalidate(vehicleDetailProvider(widget.vehicleId));
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = AppLocalizations.of(context)
              .couldNotSaveFuelLog('$error');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateText = MaterialLocalizations.of(context).formatMediumDate(_date);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addFuelLogTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('fuel-log-date'),
              onPressed: _isSaving ? null : _selectDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(dateText),
            ),
            const SizedBox(height: 12),
            _numberField(
              controller: _odometerController,
              key: const ValueKey('fuel-log-odometer'),
              label: l10n.currentOdometer,
              decimal: false,
              l10n: l10n,
            ),
            _numberField(
              controller: _litresController,
              key: const ValueKey('fuel-log-litres'),
              label: l10n.amountOfLitres,
              decimal: true,
              allowComma: true,
              mustBePositive: true,
              l10n: l10n,
            ),
            _numberField(
              controller: _costController,
              key: const ValueKey('fuel-log-cost'),
              label: l10n.totalCost,
              decimal: true,
              allowComma: true,
              l10n: l10n,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CurrencyDropdown(
                key: const ValueKey('fuel-log-currency'),
                value: _currency,
                label: l10n.currencyCode,
                enabled: !_isSaving,
                onChanged: (currency) {
                  if (currency != null) {
                    setState(() => _currency = currency);
                  }
                },
              ),
            ),
            if (_saveError != null) ...[
              const SizedBox(height: 8),
              Text(
                _saveError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveFuelLog),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required Key key,
    required String label,
    required AppLocalizations l10n,
    required bool decimal,
    bool allowComma = false,
    bool mustBePositive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: key,
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: decimal
            ? [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  final pattern = allowComma
                      ? RegExp(r'^\d*[,.]?\d*$')
                      : RegExp(r'^\d*\.?\d*$');
                  return pattern.hasMatch(newValue.text) ? newValue : oldValue;
                }),
              ]
            : [FilteringTextInputFormatter.digitsOnly],
        validator: (value) {
          final parsed = decimal
              ? double.tryParse((value?.trim() ?? '').replaceAll(',', '.'))
              : int.tryParse(value?.trim() ?? '');
          if (parsed == null) {
            return l10n.enterValidNumber;
          }
          if (parsed < 0 || (mustBePositive && parsed == 0)) {
            return mustBePositive
                ? l10n.enterValueGreaterThanZero
                : l10n.enterNonNegativeValue;
          }
          return null;
        },
      ),
    );
  }
}
