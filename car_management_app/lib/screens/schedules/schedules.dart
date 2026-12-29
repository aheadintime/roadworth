import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/maintenance_schedule.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/widgets/currency_dropdown.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SchedulesScreen extends ConsumerWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final schedules = ref.watch(allMaintenanceSchedulesProvider);
    final vehicles = ref.watch(vehicleListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.schedulesTitle),
        actions: [
          IconButton(
            tooltip: l10n.refreshSchedules,
            onPressed: () {
              ref.invalidate(allMaintenanceSchedulesProvider);
              ref.invalidate(vehicleListProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: vehicles.when(
        data: (items) => items.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _openScheduleForm(context, ref, items),
                icon: const Icon(Icons.add),
                label: Text(l10n.addMaintenanceSchedule),
              ),
        error: (error, stackTrace) => null,
        loading: () => null,
      ),
      body: schedules.when(
        data: (items) => vehicles.when(
          data: (vehicleItems) => vehicleItems.isEmpty
              ? Center(child: Text(l10n.scheduleNeedsVehicle))
              : items.isEmpty
              ? _EmptySchedules(hint: l10n.maintenanceScheduleHint)
              : _ScheduleList(schedules: items, vehicles: vehicleItems),
          error: (error, stackTrace) => _ScheduleLoadError(
            error: error,
            onRetry: () => ref.invalidate(vehicleListProvider),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => _ScheduleLoadError(
          error: error,
          onRetry: () => ref.invalidate(allMaintenanceSchedulesProvider),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _EmptySchedules extends StatelessWidget {
  const _EmptySchedules({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.event_note_outlined, size: 48),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).noMaintenanceSchedules),
          const SizedBox(height: 4),
          Text(hint, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _ScheduleLoadError extends StatelessWidget {
  const _ScheduleLoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.couldNotLoadMaintenanceSchedules),
            const SizedBox(height: 8),
            Text('$error', textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleList extends ConsumerWidget {
  const _ScheduleList({required this.schedules, required this.vehicles});

  final List<MaintenanceSchedule> schedules;
  final List<Vehicle> vehicles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesById = {for (final vehicle in vehicles) vehicle.id: vehicle};
    final sortedSchedules = [...schedules]
      ..sort((first, second) {
        if (first.isActive != second.isActive) {
          return first.isActive ? -1 : 1;
        }
        final firstDate = first.dueDate;
        final secondDate = second.dueDate;
        if (firstDate != null && secondDate != null) {
          return firstDate.compareTo(secondDate);
        }
        if (firstDate != null) {
          return -1;
        }
        if (secondDate != null) {
          return 1;
        }
        return (first.dueOdometer ?? 0).compareTo(second.dueOdometer ?? 0);
      });

    return AppContent(
      maxWidth: 1040,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 104),
        itemCount: sortedSchedules.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final schedule = sortedSchedules[index];
          final vehicle = vehiclesById[schedule.vehicleId];
          if (vehicle == null) {
            return const SizedBox.shrink();
          }
          return _ScheduleCard(schedule: schedule, vehicle: vehicle);
        },
      ),
    );
  }
}

class _ScheduleCard extends ConsumerWidget {
  const _ScheduleCard({required this.schedule, required this.vehicle});

  final MaintenanceSchedule schedule;
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDue = schedule.isDue(
      now: DateTime.now(),
      currentOdometer: vehicle.lastTrackedOdometer,
    );
    final dueText = <String>[
      if (schedule.dueDate case final date?)
        '${l10n.maintenanceDueDate}: ${MaterialLocalizations.of(context).formatMediumDate(date.toLocal())}',
      if (schedule.dueOdometer case final value?)
        '${l10n.maintenanceDueOdometer}: $value',
      if (schedule.isRecurring) l10n.recurringMaintenance,
    ].join(' · ');
    final vehicleName = vehicle.nickname.trim().isEmpty
        ? '${vehicle.make} ${vehicle.model}'
        : vehicle.nickname;
    final status = !schedule.isActive
        ? l10n.maintenanceCompleted
        : isDue
        ? l10n.maintenanceDue
        : l10n.maintenanceScheduled;

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              child: Icon(
                isDue
                    ? Icons.notification_important_outlined
                    : _scheduleIcon(schedule.scheduleType),
              ),
            ),
            title: Text(schedule.category),
            subtitle: Text(
              [
                _scheduleTypeLabel(schedule.scheduleType, l10n),
                vehicleName,
                if (schedule.note.isNotEmpty) schedule.note,
                if (dueText.isNotEmpty) dueText,
                status,
              ].join('\n'),
            ),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              enabled: schedule.isActive,
              onSelected: (action) {
                if (action == 'edit') {
                  _openScheduleForm(context, ref, [
                    vehicle,
                  ], initialSchedule: schedule);
                } else if (action == 'delete') {
                  _deleteSchedule(context, ref, schedule);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(l10n.editMaintenanceSchedule),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.deleteMaintenanceSchedule),
                ),
              ],
            ),
          ),
          if (schedule.isActive)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 8),
                child: TextButton.icon(
                  onPressed: () =>
                      _completeSchedule(context, ref, schedule, vehicle),
                  icon: const Icon(Icons.check),
                  label: Text(l10n.completeMaintenance),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

IconData _scheduleIcon(ScheduleType type) => switch (type) {
  ScheduleType.maintenance => Icons.build_outlined,
  ScheduleType.vehicleTax => Icons.receipt_long_outlined,
  ScheduleType.insurance => Icons.shield_outlined,
  ScheduleType.custom => Icons.event_note_outlined,
};

String _scheduleTypeLabel(ScheduleType type, AppLocalizations l10n) =>
    switch (type) {
      ScheduleType.maintenance => l10n.scheduleTypeMaintenance,
      ScheduleType.vehicleTax => l10n.scheduleTypeVehicleTax,
      ScheduleType.insurance => l10n.scheduleTypeInsurance,
      ScheduleType.custom => l10n.scheduleTypeCustom,
    };

Future<void> _openScheduleForm(
  BuildContext context,
  WidgetRef ref,
  List<Vehicle> vehicles, {
  MaintenanceSchedule? initialSchedule,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) =>
      _ScheduleForm(vehicles: vehicles, initialSchedule: initialSchedule),
);

Future<void> _deleteSchedule(
  BuildContext context,
  WidgetRef ref,
  MaintenanceSchedule schedule,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.deleteMaintenanceSchedule),
      content: Text(l10n.deleteMaintenanceSchedulePrompt(schedule.category)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.close),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.deleteMaintenanceSchedule),
        ),
      ],
    ),
  );
  if (confirmed != true) {
    return;
  }

  try {
    await ref.read(maintenanceScheduleRepositoryProvider).delete(schedule.id);
    _invalidateSchedules(ref, schedule.vehicleId);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maintenanceScheduleActionFailed('$error'))),
      );
    }
  }
}

Future<void> _completeSchedule(
  BuildContext context,
  WidgetRef ref,
  MaintenanceSchedule schedule,
  Vehicle vehicle,
) async {
  final l10n = AppLocalizations.of(context);
  _CompletionDetails? completion;
  if (schedule.scheduleType == ScheduleType.maintenance) {
    completion = await showDialog<_CompletionDetails>(
      context: context,
      builder: (context) => _CompleteMaintenanceDialog(schedule: schedule),
    );
  } else {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.completeMaintenance),
        content: Text(l10n.scheduleCompletionPrompt(schedule.category)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.close),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.completeMaintenance),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      completion = _CompletionDetails(
        cost: 0,
        currency: ref.read(defaultCurrencyProvider).toUpperCase(),
        note: schedule.note,
      );
    }
  }
  if (completion == null) {
    return;
  }

  try {
    await ref
        .read(maintenanceScheduleRepositoryProvider)
        .complete(
          scheduleId: schedule.id,
          completedAt: DateTime.now(),
          odometerValue: vehicle.lastTrackedOdometer,
          cost: completion.cost,
          currency: completion.currency,
          note: completion.note,
        );
    _invalidateSchedules(ref, schedule.vehicleId);
    if (schedule.scheduleType == ScheduleType.maintenance) {
      ref.invalidate(maintenanceHistoryListProvider(schedule.vehicleId));
    }
    ref.invalidate(vehicleDetailProvider(schedule.vehicleId));
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maintenanceScheduleActionFailed('$error'))),
      );
    }
  }
}

void _invalidateSchedules(WidgetRef ref, String vehicleId) {
  ref.invalidate(allMaintenanceSchedulesProvider);
  ref.invalidate(maintenanceScheduleListProvider(vehicleId));
}

class _ScheduleForm extends ConsumerStatefulWidget {
  const _ScheduleForm({required this.vehicles, this.initialSchedule});

  final List<Vehicle> vehicles;
  final MaintenanceSchedule? initialSchedule;

  @override
  ConsumerState<_ScheduleForm> createState() => _ScheduleFormState();
}

class _ScheduleFormState extends ConsumerState<_ScheduleForm> {
  final _formKey = GlobalKey<FormState>();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();
  final _odometerController = TextEditingController();
  final _repeatDaysController = TextEditingController();
  final _repeatMonthsController = TextEditingController();
  final _repeatOdometerController = TextEditingController();
  String? _selectedVehicleId;
  ScheduleType _scheduleType = ScheduleType.maintenance;
  DateTime? _dueDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final schedule = widget.initialSchedule;
    _selectedVehicleId =
        schedule?.vehicleId ??
        (widget.vehicles.length == 1 ? widget.vehicles.single.id : null);
    if (schedule != null) {
      _scheduleType = schedule.scheduleType;
      _categoryController.text = schedule.category;
      _noteController.text = schedule.note;
      _odometerController.text = schedule.dueOdometer?.toString() ?? '';
      _repeatDaysController.text = schedule.recurrenceDays?.toString() ?? '';
      _repeatMonthsController.text =
          schedule.recurrenceMonths?.toString() ?? '';
      _repeatOdometerController.text =
          schedule.recurrenceOdometer?.toString() ?? '';
      _dueDate = schedule.dueDate;
    }
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _noteController.dispose();
    _odometerController.dispose();
    _repeatDaysController.dispose();
    _repeatMonthsController.dispose();
    _repeatOdometerController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      setState(() => _dueDate = selected);
    }
  }

  void _selectScheduleType(ScheduleType? type) {
    if (type == null) {
      return;
    }
    setState(() {
      _scheduleType = type;
      if ((type == ScheduleType.vehicleTax || type == ScheduleType.insurance) &&
          _repeatMonthsController.text.trim().isEmpty) {
        _repeatMonthsController.text = '12';
      }
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final vehicleId = _selectedVehicleId;
    if (vehicleId == null) {
      setState(() => _errorMessage = l10n.scheduleNeedsVehicle);
      return;
    }
    final dueOdometer = _scheduleType == ScheduleType.maintenance
        ? int.tryParse(_odometerController.text.trim())
        : null;
    final recurrenceDays = _scheduleType == ScheduleType.maintenance
        ? int.tryParse(_repeatDaysController.text.trim())
        : null;
    final recurrenceMonths = _scheduleType == ScheduleType.maintenance
        ? null
        : int.tryParse(_repeatMonthsController.text.trim());
    final recurrenceOdometer = _scheduleType == ScheduleType.maintenance
        ? int.tryParse(_repeatOdometerController.text.trim())
        : null;
    if (_scheduleType != ScheduleType.maintenance && _dueDate == null) {
      setState(() => _errorMessage = l10n.scheduleNeedsDueDate);
      return;
    }
    if (_dueDate == null && dueOdometer == null) {
      setState(() => _errorMessage = l10n.maintenanceScheduleNeedsThreshold);
      return;
    }
    if ((recurrenceDays != null || recurrenceMonths != null) &&
        _dueDate == null) {
      setState(() => _errorMessage = l10n.maintenanceRepeatNeedsDate);
      return;
    }
    if (recurrenceOdometer != null && dueOdometer == null) {
      setState(() => _errorMessage = l10n.maintenanceRepeatNeedsOdometer);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final previous = widget.initialSchedule;
    final dto = MaintenanceScheduleDto(
      id: previous?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      vehicleId: vehicleId,
      scheduleType: _scheduleType.value,
      category: _categoryController.text.trim(),
      note: _noteController.text.trim(),
      dueDate: _dueDate,
      dueOdometer: dueOdometer,
      recurrenceDays: recurrenceDays,
      recurrenceMonths: recurrenceMonths,
      recurrenceOdometer: recurrenceOdometer,
      isActive: previous?.isActive ?? true,
      completedAt: previous?.completedAt,
    );

    try {
      final repository = ref.read(maintenanceScheduleRepositoryProvider);
      if (previous == null) {
        await repository.create(dto);
      } else {
        await repository.update(previous.id, dto);
      }
      _invalidateSchedules(ref, vehicleId);
      if (previous != null && previous.vehicleId != vehicleId) {
        ref.invalidate(maintenanceScheduleListProvider(previous.vehicleId));
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = l10n.maintenanceScheduleActionFailed('$error');
        });
      }
    }
  }

  String? _validateOptionalPositiveInt(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return l10n.enterWholeNumber;
    }
    if (parsed <= 0) {
      return l10n.enterValueGreaterThanZero;
    }
    return null;
  }

  String? _validateOptionalOdometer(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return l10n.enterWholeNumber;
    }
    if (parsed < 0) {
      return l10n.enterNonNegativeValue;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateText = _dueDate == null
        ? l10n.noDueDate
        : MaterialLocalizations.of(context).formatMediumDate(_dueDate!);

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
              widget.initialSchedule == null
                  ? l10n.addMaintenanceSchedule
                  : l10n.editMaintenanceSchedule,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: const ValueKey('schedule-vehicle'),
              initialValue: _selectedVehicleId,
              decoration: InputDecoration(labelText: l10n.scheduleVehicle),
              items: widget.vehicles
                  .map(
                    (vehicle) => DropdownMenuItem(
                      value: vehicle.id,
                      child: Text(_vehicleName(vehicle)),
                    ),
                  )
                  .toList(),
              onChanged: widget.initialSchedule == null
                  ? (value) => setState(() => _selectedVehicleId = value)
                  : null,
              validator: (value) =>
                  value == null ? l10n.scheduleNeedsVehicle : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ScheduleType>(
              key: const ValueKey('schedule-type'),
              initialValue: _scheduleType,
              decoration: InputDecoration(labelText: l10n.scheduleType),
              items: ScheduleType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(_scheduleTypeLabel(type, l10n)),
                    ),
                  )
                  .toList(),
              onChanged: _selectScheduleType,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('schedule-category'),
              controller: _categoryController,
              decoration: InputDecoration(labelText: l10n.scheduleName),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.enterCategory
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('schedule-note'),
              controller: _noteController,
              decoration: InputDecoration(labelText: l10n.note),
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('schedule-date'),
              onPressed: _isSaving ? null : _selectDate,
              icon: const Icon(Icons.calendar_today),
              label: Text('${l10n.maintenanceDueDate}: $dateText'),
            ),
            if (_dueDate != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _isSaving
                      ? null
                      : () => setState(() => _dueDate = null),
                  child: Text(l10n.clearDate),
                ),
              ),
            if (_scheduleType == ScheduleType.maintenance) ...[
              const SizedBox(height: 8),
              _numberField(
                controller: _odometerController,
                key: const ValueKey('schedule-odometer'),
                label: l10n.maintenanceDueOdometer,
                validator: (value) => _validateOptionalOdometer(value, l10n),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.maintenanceRepeatHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (_scheduleType == ScheduleType.maintenance)
              _numberField(
                controller: _repeatDaysController,
                key: const ValueKey('schedule-repeat-days'),
                label: l10n.maintenanceRepeatDays,
                validator: (value) => _validateOptionalPositiveInt(value, l10n),
              )
            else
              _numberField(
                controller: _repeatMonthsController,
                key: const ValueKey('schedule-repeat-months'),
                label: l10n.scheduleRepeatMonths,
                validator: (value) => _validateOptionalPositiveInt(value, l10n),
              ),
            if (_scheduleType == ScheduleType.maintenance) ...[
              const SizedBox(height: 12),
              _numberField(
                controller: _repeatOdometerController,
                key: const ValueKey('schedule-repeat-odometer'),
                label: l10n.maintenanceRepeatOdometer,
                validator: (value) => _validateOptionalPositiveInt(value, l10n),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveMaintenanceSchedule),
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
    required FormFieldValidator<String> validator,
  }) => TextFormField(
    key: key,
    controller: controller,
    decoration: InputDecoration(labelText: label),
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    validator: validator,
  );
}

String _vehicleName(Vehicle vehicle) => vehicle.nickname.trim().isEmpty
    ? '${vehicle.make} ${vehicle.model}'
    : vehicle.nickname;

class _CompletionDetails {
  const _CompletionDetails({
    required this.cost,
    required this.currency,
    required this.note,
  });

  final double cost;
  final String currency;
  final String note;
}

class _CompleteMaintenanceDialog extends ConsumerStatefulWidget {
  const _CompleteMaintenanceDialog({required this.schedule});

  final MaintenanceSchedule schedule;

  @override
  ConsumerState<_CompleteMaintenanceDialog> createState() =>
      _CompleteMaintenanceDialogState();
}

class _CompleteMaintenanceDialogState
    extends ConsumerState<_CompleteMaintenanceDialog> {
  final _costController = TextEditingController();
  late final _noteController = TextEditingController(
    text: widget.schedule.note,
  );
  late String _currency;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currency = ref.read(defaultCurrencyProvider).toUpperCase();
  }

  @override
  void dispose() {
    _costController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _complete() {
    final l10n = AppLocalizations.of(context);
    final cost = double.tryParse(_costController.text.trim());
    if (cost == null || cost < 0) {
      setState(() => _errorMessage = l10n.enterNonNegativeValue);
      return;
    }
    Navigator.of(context).pop(
      _CompletionDetails(
        cost: cost,
        currency: _currency,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.completeMaintenance),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _costController,
              decoration: InputDecoration(labelText: l10n.cost),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 12),
            CurrencyDropdown(
              value: _currency,
              label: l10n.currencyCode,
              onChanged: (currency) {
                if (currency != null) {
                  setState(() => _currency = currency);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(labelText: l10n.note),
              minLines: 1,
              maxLines: 4,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        FilledButton(
          onPressed: _complete,
          child: Text(l10n.completeMaintenance),
        ),
      ],
    );
  }
}
