import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/maintenance_schedule.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/widgets/currency_dropdown.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MaintenanceSchedulesTab extends ConsumerWidget {
  const MaintenanceSchedulesTab({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final schedules = ref.watch(maintenanceScheduleListProvider(vehicleId));

    return Stack(
      children: [
        schedules.when(
          data: (items) => items.isEmpty
              ? _EmptyMaintenanceSchedules(vehicleId: vehicleId)
              : _MaintenanceScheduleList(
                  vehicleId: vehicleId,
                  schedules: items,
                ),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.couldNotLoadMaintenanceSchedules),
                  const SizedBox(height: 8),
                  Text('$error', textAlign: TextAlign.center),
                  TextButton(
                    onPressed: () => ref.invalidate(
                      maintenanceScheduleListProvider(vehicleId),
                    ),
                    child: Text(l10n.tryAgain),
                  ),
                ],
              ),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () => _openScheduleForm(context, vehicleId),
            icon: const Icon(Icons.add),
            label: Text(l10n.addMaintenanceSchedule),
          ),
        ),
      ],
    );
  }
}

class _EmptyMaintenanceSchedules extends StatelessWidget {
  const _EmptyMaintenanceSchedules({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_note_outlined, size: 48),
            const SizedBox(height: 12),
            Text(l10n.noMaintenanceSchedules),
            const SizedBox(height: 4),
            Text(l10n.maintenanceScheduleHint, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _MaintenanceScheduleList extends ConsumerWidget {
  const _MaintenanceScheduleList({
    required this.vehicleId,
    required this.schedules,
  });

  final String vehicleId;
  final List<MaintenanceSchedule> schedules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(vehicleDetailProvider(vehicleId)).value;
    final currentOdometer = vehicle?.lastTrackedOdometer ?? 0;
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

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: sortedSchedules.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _MaintenanceScheduleCard(
        vehicleId: vehicleId,
        schedule: sortedSchedules[index],
        currentOdometer: currentOdometer,
      ),
    );
  }
}

class _MaintenanceScheduleCard extends ConsumerWidget {
  const _MaintenanceScheduleCard({
    required this.vehicleId,
    required this.schedule,
    required this.currentOdometer,
  });

  final String vehicleId;
  final MaintenanceSchedule schedule;
  final int currentOdometer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDue = schedule.isDue(
      now: DateTime.now(),
      currentOdometer: currentOdometer,
    );
    final dueText = <String>[
      if (schedule.dueDate case final date?)
        '${l10n.maintenanceDueDate}: ${MaterialLocalizations.of(context).formatMediumDate(date.toLocal())}',
      if (schedule.dueOdometer case final value?)
        '${l10n.maintenanceDueOdometer}: $value',
      if (schedule.isRecurring) l10n.recurringMaintenance,
    ].join(' · ');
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
                    : Icons.build_outlined,
              ),
            ),
            title: Text(schedule.category),
            subtitle: Text(
              [
                if (schedule.note.isNotEmpty) schedule.note,
                if (dueText.isNotEmpty) dueText,
                status,
              ].join('\n'),
            ),
            isThreeLine: dueText.isNotEmpty && schedule.note.isNotEmpty,
            trailing: PopupMenuButton<String>(
              enabled: schedule.isActive,
              onSelected: (action) {
                if (action == 'edit') {
                  _openScheduleForm(
                    context,
                    vehicleId,
                    initialSchedule: schedule,
                  );
                } else if (action == 'delete') {
                  _deleteSchedule(context, ref, vehicleId, schedule);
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
                      _completeSchedule(context, ref, vehicleId, schedule),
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

Future<void> _openScheduleForm(
  BuildContext context,
  String vehicleId, {
  MaintenanceSchedule? initialSchedule,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => MaintenanceScheduleForm(
      vehicleId: vehicleId,
      initialSchedule: initialSchedule,
    ),
  );
}

Future<void> _deleteSchedule(
  BuildContext context,
  WidgetRef ref,
  String vehicleId,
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
    ref.invalidate(maintenanceScheduleListProvider(vehicleId));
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
  String vehicleId,
  MaintenanceSchedule schedule,
) async {
  final l10n = AppLocalizations.of(context);
  final completion = await showDialog<_CompletionDetails>(
    context: context,
    builder: (context) => _CompleteMaintenanceDialog(schedule: schedule),
  );
  if (completion == null) {
    return;
  }

  try {
    final vehicle = await ref.read(vehicleDetailProvider(vehicleId).future);
    if (vehicle == null) {
      throw StateError('The vehicle no longer exists.');
    }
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
    ref.invalidate(maintenanceScheduleListProvider(vehicleId));
    ref.invalidate(maintenanceHistoryListProvider(vehicleId));
    ref.invalidate(vehicleDetailProvider(vehicleId));
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.maintenanceScheduleActionFailed('$error'))),
      );
    }
  }
}

class MaintenanceScheduleForm extends ConsumerStatefulWidget {
  const MaintenanceScheduleForm({
    required this.vehicleId,
    this.initialSchedule,
    super.key,
  });

  final String vehicleId;
  final MaintenanceSchedule? initialSchedule;

  @override
  ConsumerState<MaintenanceScheduleForm> createState() =>
      _MaintenanceScheduleFormState();
}

class _MaintenanceScheduleFormState
    extends ConsumerState<MaintenanceScheduleForm> {
  final _formKey = GlobalKey<FormState>();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();
  final _odometerController = TextEditingController();
  final _repeatDaysController = TextEditingController();
  final _repeatOdometerController = TextEditingController();
  DateTime? _dueDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final schedule = widget.initialSchedule;
    if (schedule != null) {
      _categoryController.text = schedule.category;
      _noteController.text = schedule.note;
      _odometerController.text = schedule.dueOdometer?.toString() ?? '';
      _repeatDaysController.text = schedule.recurrenceDays?.toString() ?? '';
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

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final dueOdometer = int.tryParse(_odometerController.text.trim());
    final recurrenceDays = int.tryParse(_repeatDaysController.text.trim());
    final recurrenceOdometer = int.tryParse(
      _repeatOdometerController.text.trim(),
    );
    if (_dueDate == null && dueOdometer == null) {
      setState(() => _errorMessage = l10n.maintenanceScheduleNeedsThreshold);
      return;
    }
    if (recurrenceDays != null && _dueDate == null) {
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
      vehicleId: widget.vehicleId,
      category: _categoryController.text.trim(),
      note: _noteController.text.trim(),
      dueDate: _dueDate,
      dueOdometer: dueOdometer,
      recurrenceDays: recurrenceDays,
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
      ref.invalidate(maintenanceScheduleListProvider(widget.vehicleId));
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
            TextFormField(
              key: const ValueKey('maintenance-schedule-category'),
              controller: _categoryController,
              decoration: InputDecoration(labelText: l10n.category),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.enterCategory
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('maintenance-schedule-note'),
              controller: _noteController,
              decoration: InputDecoration(labelText: l10n.note),
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('maintenance-schedule-date'),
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
            const SizedBox(height: 8),
            _numberField(
              controller: _odometerController,
              key: const ValueKey('maintenance-schedule-odometer'),
              label: l10n.maintenanceDueOdometer,
              validator: (value) => _validateOptionalOdometer(value, l10n),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.maintenanceRepeatHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            _numberField(
              controller: _repeatDaysController,
              key: const ValueKey('maintenance-schedule-repeat-days'),
              label: l10n.maintenanceRepeatDays,
              validator: (value) => _validateOptionalPositiveInt(value, l10n),
            ),
            const SizedBox(height: 12),
            _numberField(
              controller: _repeatOdometerController,
              key: const ValueKey('maintenance-schedule-repeat-odometer'),
              label: l10n.maintenanceRepeatOdometer,
              validator: (value) => _validateOptionalPositiveInt(value, l10n),
            ),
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
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: validator,
    );
  }
}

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
