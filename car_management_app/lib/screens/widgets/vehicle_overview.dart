import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/widgets/detail_row.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fuel_statistics_overview.dart';

class VehicleOverview extends ConsumerWidget {
  const VehicleOverview({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppContent(
      maxWidth: 920,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '${vehicle.make} ${vehicle.model}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                DetailRow(label: l10n.year, value: '${vehicle.year}'),
                DetailRow(label: l10n.plate, value: vehicle.plate),
                DetailRow(label: l10n.vin, value: vehicle.vin),
                DetailRow(
                  label: l10n.startingOdometer,
                  value: '${vehicle.startingOdometer}',
                ),
                DetailRow(
                  label: l10n.currentOdometer,
                  value: '${vehicle.lastTrackedOdometer}',
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) =>
                  OdometerLogCreationBottomSheet(vehicleId: vehicle.id),
            ),
            icon: const Icon(Icons.add),
            label: Text(l10n.addOdometerLog),
          ),
          const SizedBox(height: 28),
          FuelStatisticsOverview(vehicle: vehicle),
        ],
      ),
    );
  }
}

class OdometerLogCreationBottomSheet extends ConsumerStatefulWidget {
  const OdometerLogCreationBottomSheet({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  ConsumerState<OdometerLogCreationBottomSheet> createState() =>
      _OdometerLogCreationBottomSheetState();
}

class _OdometerLogCreationBottomSheetState
    extends ConsumerState<OdometerLogCreationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _odometerController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _isSaving = false;
  String? _saveError;

  @override
  void dispose() {
    _odometerController.dispose();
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

    final log = OdometerLogDto(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      vehicleId: widget.vehicleId,
      date: _date,
      odometerValue: int.parse(_odometerController.text.trim()),
    );

    try {
      await ref.read(odometerLogRepositoryProvider).create(log);
      ref.invalidate(vehicleDetailProvider(widget.vehicleId));
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = AppLocalizations.of(context)
              .couldNotSaveOdometerLog('$error');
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
              l10n.addOdometerLog,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('odometer-log-date'),
              onPressed: _isSaving ? null : _selectDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(dateText),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('odometer-log-value'),
              controller: _odometerController,
              decoration: InputDecoration(labelText: l10n.odometerValue),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.enterOdometerValue
                  : null,
            ),
            if (_saveError != null) ...[
              const SizedBox(height: 8),
              Text(
                _saveError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveOdometerLog),
            ),
          ],
        ),
      ),
    );
  }
}
