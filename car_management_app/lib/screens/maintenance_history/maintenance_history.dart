import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/screens/maintenance_history_detail/maintenance_history_detail.dart';
import 'package:car_management_app/screens/maintenance_history/maintenance_schedules.dart';
import 'package:car_management_app/screens/widgets/currency_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';

class MaintenanceHistoryTab extends StatelessWidget {
  const MaintenanceHistoryTab({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.maintenanceHistoryTab),
              Tab(text: l10n.maintenanceSchedulesTab),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _MaintenanceHistoryRecordsTab(vehicleId: vehicleId),
                MaintenanceSchedulesTab(vehicleId: vehicleId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MaintenanceHistoryRecordsTab extends ConsumerWidget {
  const _MaintenanceHistoryRecordsTab({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final records = ref.watch(maintenanceHistoryListProvider(vehicleId));

    return Stack(
      children: [
        records.when(
          data: (items) => items.isEmpty
              ? const _EmptyMaintenanceHistory()
              : _MaintenanceHistoryList(records: items),
          error: (error, stackTrace) => _MaintenanceHistoryError(
            error: error,
            onRetry: () =>
                ref.invalidate(maintenanceHistoryListProvider(vehicleId)),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) =>
                  MaintenanceHistoryCreationBottomSheet(vehicleId: vehicleId),
            ),
            icon: const Icon(Icons.add),
            label: Text(l10n.addMaintenanceRecord),
          ),
        ),
      ],
    );
  }
}

class _MaintenanceHistoryList extends StatelessWidget {
  const _MaintenanceHistoryList({required this.records});

  final List<MaintenanceHistory> records;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: records.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) =>
          _MaintenanceHistoryCard(record: records[index]),
    );
  }
}

class _MaintenanceHistoryCard extends StatelessWidget {
  const _MaintenanceHistoryCard({required this.record});

  final MaintenanceHistory record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(record.date.toLocal());

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.build_outlined)),
        title: Text(record.category),
        subtitle: Text(l10n.maintenanceHistorySubtitle(date, record.note)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(record.cost.toString()),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) =>
                MaintenanceHistoryDetailScreen(record: record),
          ),
        ),
      ),
    );
  }
}

class _EmptyMaintenanceHistory extends StatelessWidget {
  const _EmptyMaintenanceHistory();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.build_outlined, size: 48),
            const SizedBox(height: 12),
            Text(l10n.noMaintenanceRecordsYet),
            const SizedBox(height: 4),
            Text(l10n.maintenanceEmptyHint),
          ],
        ),
      ),
    );
  }
}

class _MaintenanceHistoryError extends StatelessWidget {
  const _MaintenanceHistoryError({required this.error, required this.onRetry});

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
            Text(l10n.couldNotLoadMaintenanceHistory),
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

class MaintenanceHistoryCreationBottomSheet extends ConsumerStatefulWidget {
  const MaintenanceHistoryCreationBottomSheet({
    required this.vehicleId,
    super.key,
  });

  final String vehicleId;

  @override
  ConsumerState<MaintenanceHistoryCreationBottomSheet> createState() =>
      _MaintenanceHistoryCreationBottomSheetState();
}

class _MaintenanceHistoryCreationBottomSheetState
    extends ConsumerState<MaintenanceHistoryCreationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();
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
    _categoryController.dispose();
    _noteController.dispose();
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
      final cost = Money.parse(_costController.text.trim(), isoCode: currency);
      final record = MaintenanceHistoryItemDto(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        vehicleId: widget.vehicleId,
        date: _date,
        category: _categoryController.text.trim(),
        note: _noteController.text.trim(),
        cost: cost.toDouble(),
        currency: currency,
      );
      await ref.read(maintenanceHistoryRepositoryProvider).create(record);
      ref.invalidate(maintenanceHistoryListProvider(widget.vehicleId));
      ref.invalidate(vehicleDetailProvider(widget.vehicleId));
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = AppLocalizations.of(context)
              .couldNotSaveMaintenanceRecord('$error');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              l10n.addMaintenanceRecord,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('maintenance-date'),
              onPressed: _isSaving ? null : _selectDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                MaterialLocalizations.of(context).formatMediumDate(_date),
              ),
            ),
            const SizedBox(height: 12),
            _textField(
              controller: _categoryController,
              key: const ValueKey('maintenance-category'),
              label: l10n.category,
              requiredMessage: l10n.enterCategory,
            ),
            _textField(
              controller: _noteController,
              key: const ValueKey('maintenance-note'),
              label: l10n.note,
              requiredMessage: l10n.enterNote,
              minLines: 2,
              maxLines: 16,
            ),
            _costField(l10n),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CurrencyDropdown(
                key: const ValueKey('maintenance-currency'),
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
                  : Text(l10n.saveMaintenanceRecord),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required Key key,
    required String label,
    required String requiredMessage,
    int? minLines,
    int? maxLines = 1,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: key,
        controller: controller,
        decoration: InputDecoration(labelText: label),
        minLines: minLines,
        maxLines: maxLines,
        textCapitalization: textCapitalization,
        validator: (value) =>
            value == null || value.trim().isEmpty ? requiredMessage : null,
      ),
    );
  }

  Widget _costField(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: const ValueKey('maintenance-cost'),
        controller: _costController,
        decoration: InputDecoration(labelText: l10n.cost),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        validator: (value) {
          final cost = double.tryParse(value?.trim() ?? '');
          if (cost == null) {
            return l10n.enterValidCost;
          }
          if (cost < 0) {
            return l10n.enterNonNegativeCost;
          }
          return null;
        },
      ),
    );
  }
}
