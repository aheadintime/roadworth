import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/vehicle.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/notifications/notification_list.dart';
import 'package:car_management_app/screens/profile/profile.dart';
import 'package:car_management_app/screens/schedules/schedules.dart';
import 'package:car_management_app/screens/vehicle_detail/vehicle_detail.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VehicleListScreen extends ConsumerStatefulWidget {
  const VehicleListScreen({super.key});

  @override
  ConsumerState<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends ConsumerState<VehicleListScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 900;
        final destinations = [
          (
            icon: const Icon(Icons.directions_car_outlined),
            selectedIcon: const Icon(Icons.directions_car),
            label: l10n.vehiclesTitle,
          ),
          (
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note),
            label: l10n.schedulesTitle,
          ),
        ];
        return Scaffold(
          body: Row(
            children: [
              if (useRail)
                NavigationRail(
                  key: const ValueKey('main-navigation-rail'),
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: [
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: destination.icon,
                        selectedIcon: destination.selectedIcon,
                        label: Text(destination.label),
                      ),
                  ],
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _selectedIndex == 0
                      ? const _VehicleListTab(key: ValueKey('vehicles-tab'))
                      : const SchedulesScreen(key: ValueKey('schedules-tab')),
                ),
              ),
            ],
          ),
          bottomNavigationBar: useRail
              ? null
              : NavigationBar(
                  key: const ValueKey('main-navigation-bar'),
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: [
                    for (final destination in destinations)
                      NavigationDestination(
                        icon: destination.icon,
                        selectedIcon: destination.selectedIcon,
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _VehicleListTab extends ConsumerWidget {
  const _VehicleListTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vehicles = ref.watch(vehicleListProvider);
    final unreadNotificationCount = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vehiclesTitle),
        actions: [
          _NotificationsAction(unreadCount: unreadNotificationCount),
          IconButton(
            tooltip: l10n.profileTooltip,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const ProfileScreen(),
              ),
            ),
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            onPressed: () => ref.invalidate(vehicleListProvider),
            tooltip: l10n.refreshVehicles,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => const VehicleCreationBottomSheet(),
        ),
        icon: const Icon(Icons.add),
        label: Text(l10n.addVehicle),
      ),
      body: vehicles.when(
        data: (items) => items.isEmpty
            ? const _EmptyVehicleList()
            : _VehicleList(vehicles: items),
        error: (error, stackTrace) => _VehicleListError(
          error: error,
          onRetry: () => ref.invalidate(vehicleListProvider),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _NotificationsAction extends ConsumerWidget {
  const _NotificationsAction({required this.unreadCount});

  final AsyncValue<int> unreadCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final label = unreadCount.when<Widget?>(
      data: (count) => count > 0 ? Text('$count') : null,
      error: (error, stackTrace) => const Text('!'),
      loading: () => null,
    );

    return Badge(
      isLabelVisible: label != null,
      label: label,
      child: IconButton(
        tooltip: unreadCount.hasError
            ? l10n.couldNotLoadNotifications
            : l10n.notificationsTitle,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => const NotificationListScreen(),
            ),
          );
          ref.invalidate(notificationListProvider);
          ref.invalidate(unreadNotificationCountProvider);
        },
        icon: const Icon(Icons.notifications_none_outlined),
      ),
    );
  }
}

class VehicleCreationBottomSheet extends ConsumerStatefulWidget {
  const VehicleCreationBottomSheet({super.key});

  @override
  ConsumerState<VehicleCreationBottomSheet> createState() =>
      _VehicleCreationBottomSheetState();
}

class _VehicleCreationBottomSheetState
    extends ConsumerState<VehicleCreationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _plateController = TextEditingController();
  final _vinController = TextEditingController();
  final _odometerController = TextEditingController();
  final _nicknameController = TextEditingController();
  bool _isSaving = false;
  String? _saveError;

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _plateController.dispose();
    _vinController.dispose();
    _odometerController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final vehicle = Vehicle(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      plate: _plateController.text.trim(),
      vin: _vinController.text.trim(),
      startingOdometer: int.parse(_odometerController.text.trim()),
      nickname: _nicknameController.text.trim(),
    );

    try {
      await ref.read(vehicleServiceProvider).create(vehicle);
      ref.invalidate(vehicleListProvider);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = AppLocalizations.of(context)
              .couldNotSaveVehicle('$error');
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
              l10n.addVehicle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            _textField(
              controller: _makeController,
              label: l10n.make,
              key: const ValueKey('vehicle-make'),
              l10n: l10n,
            ),
            _textField(
              controller: _modelController,
              label: l10n.model,
              key: const ValueKey('vehicle-model'),
              l10n: l10n,
            ),
            _textField(
              controller: _yearController,
              label: l10n.year,
              key: const ValueKey('vehicle-year'),
              keyboardType: TextInputType.number,
              validator: (value) => _integerValidator(value, l10n),
              l10n: l10n,
            ),
            _textField(
              controller: _plateController,
              label: l10n.plate,
              key: const ValueKey('vehicle-plate'),
              l10n: l10n,
            ),
            _textField(
              controller: _vinController,
              label: l10n.vin,
              key: const ValueKey('vehicle-vin'),
              l10n: l10n,
            ),
            _textField(
              controller: _odometerController,
              label: l10n.startingOdometer,
              key: const ValueKey('vehicle-odometer'),
              keyboardType: TextInputType.number,
              validator: (value) => _integerValidator(value, l10n),
              l10n: l10n,
            ),
            _textField(
              controller: _nicknameController,
              label: l10n.nicknameOptional,
              key: const ValueKey('vehicle-nickname'),
              required: false,
              l10n: l10n,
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
                  : Text(l10n.saveVehicle),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required Key key,
    required AppLocalizations l10n,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: key,
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: keyboardType,
        validator:
            validator ??
            (value) => required && (value == null || value.trim().isEmpty)
                ? l10n.enterFieldValue(label.toLowerCase())
                : null,
      ),
    );
  }

  String? _integerValidator(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.thisFieldIsRequired;
    }
    if (int.tryParse(value.trim()) == null) {
      return l10n.enterWholeNumber;
    }
    return null;
  }
}

class _VehicleList extends StatelessWidget {
  const _VehicleList({required this.vehicles});

  final List<Vehicle> vehicles;

  @override
  Widget build(BuildContext context) {
    return AppContent(
      maxWidth: 1040,
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: vehicles.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _VehicleListTile(vehicle: vehicles[index]),
      ),
    );
  }
}

class _VehicleListTile extends StatelessWidget {
  const _VehicleListTile({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nickname = vehicle.nickname.trim();
    final title = nickname.isEmpty
        ? '${vehicle.make} ${vehicle.model}'
        : nickname;

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.directions_car)),
        title: Text(title),
        subtitle: Text(
          l10n.vehicleListSubtitle(
            vehicle.year,
            vehicle.plate,
            vehicle.startingOdometer,
          ),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => VehicleDetailScreen(vehicleId: vehicle.id),
          ),
        ),
      ),
    );
  }
}

class _EmptyVehicleList extends StatelessWidget {
  const _EmptyVehicleList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car_outlined, size: 48),
            SizedBox(height: 12),
            Text(l10n.noVehiclesYet),
            SizedBox(height: 4),
            Text(l10n.vehiclesEmptyHint),
          ],
        ),
      ),
    );
  }
}

class _VehicleListError extends StatelessWidget {
  const _VehicleListError({required this.error, required this.onRetry});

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
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(l10n.couldNotLoadVehicles),
            const SizedBox(height: 8),
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 12),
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
