import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/vehicle_timeline_entry.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/maintenance_history_detail/maintenance_history_detail.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class VehicleTimelineTab extends ConsumerStatefulWidget {
  const VehicleTimelineTab({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  ConsumerState<VehicleTimelineTab> createState() => _VehicleTimelineTabState();
}

class _VehicleTimelineTabState extends ConsumerState<VehicleTimelineTab> {
  int? _periodDays;
  String _searchQuery = '';
  final _selectedTypes = Set<VehicleTimelineEntryType>.of(
    VehicleTimelineEntryType.values,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timeline = ref.watch(vehicleTimelineProvider(widget.vehicleId));
    return timeline.when(
      data: (items) => _buildTimeline(context, l10n, items),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.couldNotLoadVehicleTimeline),
              const SizedBox(height: 8),
              Text('$error', textAlign: TextAlign.center),
              TextButton.icon(
                onPressed: () =>
                    ref.invalidate(vehicleTimelineProvider(widget.vehicleId)),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.tryAgain),
              ),
            ],
          ),
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildTimeline(
    BuildContext context,
    AppLocalizations l10n,
    List<VehicleTimelineEntry> items,
  ) {
    final now = DateTime.now();
    final query = _searchQuery.trim().toLowerCase();
    final filteredItems = items
        .where(
          (entry) =>
              _selectedTypes.contains(entry.type) &&
              _isInDateRange(entry.date, now) &&
              (query.isEmpty || _matchesSearch(entry, query)),
        )
        .toList();

    return AppContent(
      maxWidth: 960,
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: filteredItems.isEmpty ? 2 : filteredItems.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildFilters(context, l10n);
          }
          if (filteredItems.isEmpty) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(l10n.timelineNoActivity),
              ),
            );
          }
          return _buildEntryCard(context, l10n, filteredItems[index - 1]);
        },
      ),
    );
  }

  Widget _buildFilters(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.timelineTab, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('timeline-search'),
          decoration: InputDecoration(
            labelText: l10n.timelineSearch,
            hintText: l10n.timelineSearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) => setState(() => _searchQuery = value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int?>(
          key: const ValueKey('timeline-period'),
          initialValue: _periodDays,
          decoration: InputDecoration(
            labelText: l10n.timelineDateRange,
            prefixIcon: const Icon(Icons.date_range_outlined),
          ),
          items: [
            DropdownMenuItem(value: 30, child: Text(l10n.timelineLast30Days)),
            DropdownMenuItem(value: 90, child: Text(l10n.timelineLast90Days)),
            DropdownMenuItem(value: 365, child: Text(l10n.timelineLastYear)),
            DropdownMenuItem(value: null, child: Text(l10n.timelineAllTime)),
          ],
          onChanged: (period) => setState(() => _periodDays = period),
        ),
        const SizedBox(height: 12),
        Text(l10n.timelineActivityTypes),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final type in VehicleTimelineEntryType.values)
              FilterChip(
                label: Text(_typeLabel(l10n, type)),
                selected: _selectedTypes.contains(type),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _selectedTypes.add(type);
                  } else {
                    _selectedTypes.remove(type);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEntryCard(
    BuildContext context,
    AppLocalizations l10n,
    VehicleTimelineEntry entry,
  ) {
    final (icon, title, subtitle) = switch (entry) {
      FuelTimelineEntry(:final log) => (
        Icons.local_gas_station_outlined,
        l10n.timelineFuelEntry,
        l10n.timelineFuelDetails(
          log.amountOfLitres.toStringAsFixed(2),
          log.totalCost.toString(),
          log.currentOdometerValue,
        ),
      ),
      OdometerTimelineEntry(:final log) => (
        Icons.speed_outlined,
        l10n.timelineOdometerEntry,
        l10n.timelineOdometerDetails(log.odometerValue),
      ),
      MaintenanceTimelineEntry(:final record) => (
        Icons.build_outlined,
        record.category,
        l10n.timelineMaintenanceDetails(record.note, record.cost.toString()),
      ),
      ScheduleTimelineEntry(:final schedule) => (
        Icons.event_note_outlined,
        l10n.timelineReminderEntry(schedule.category),
        l10n.timelineScheduleDetails(
          schedule.dueDate == null
              ? l10n.notAvailable
              : MaterialLocalizations.of(context)
                    .formatMediumDate(schedule.dueDate!.toLocal()),
          schedule.dueOdometer?.toString() ?? l10n.notAvailable,
        ),
      ),
      DocumentTimelineEntry(:final document, :final maintenanceRecord) => (
        document.contentType == 'application/pdf'
            ? Icons.picture_as_pdf_outlined
            : Icons.image_outlined,
        document.fileName,
        l10n.timelineDocumentSubtitle(
          maintenanceRecord?.category ?? l10n.maintenanceTab,
        ),
      ),
    };

    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Text(
          MaterialLocalizations.of(context)
              .formatMediumDate(entry.date.toLocal()),
          style: Theme.of(context).textTheme.labelSmall,
        ),
        onTap: () => _openEntry(context, l10n, entry),
      ),
    );
  }

  Future<void> _openEntry(
    BuildContext context,
    AppLocalizations l10n,
    VehicleTimelineEntry entry,
  ) async {
    switch (entry) {
      case FuelTimelineEntry(:final log):
        await _showEntryDetails(
          context,
          l10n.timelineFuelEntry,
          l10n.timelineFuelDetails(
            log.amountOfLitres.toStringAsFixed(2),
            log.totalCost.toString(),
            log.currentOdometerValue,
          ),
        );
      case OdometerTimelineEntry(:final log):
        await _showEntryDetails(
          context,
          l10n.timelineOdometerEntry,
          l10n.timelineOdometerDetails(log.odometerValue),
        );
      case MaintenanceTimelineEntry(:final record):
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) =>
                MaintenanceHistoryDetailScreen(record: record),
          ),
        );
      case ScheduleTimelineEntry(:final schedule):
        await _showEntryDetails(
          context,
          schedule.category,
          l10n.timelineScheduleDetails(
            schedule.dueDate == null
                ? l10n.notAvailable
                : MaterialLocalizations.of(context)
                      .formatMediumDate(schedule.dueDate!.toLocal()),
            schedule.dueOdometer?.toString() ?? l10n.notAvailable,
          ),
        );
      case DocumentTimelineEntry(:final document):
        try {
          final url = await ref
              .read(maintenanceDocumentRepositoryProvider)
              .createSignedUrl(document.storagePath);
          if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
            throw StateError('The signed document link could not be opened.');
          }
        } catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.couldNotOpenMaintenanceDocument('$error')),
              ),
            );
          }
        }
    }
  }

  Future<void> _showEntryDetails(
    BuildContext context,
    String title,
    String details,
  ) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(details),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).close),
        ),
      ],
    ),
  );

  bool _isInDateRange(DateTime date, DateTime now) {
    if (_periodDays == null) {
      return true;
    }
    final firstDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: _periodDays! - 1));
    return !date.isBefore(firstDay) && !date.isAfter(now);
  }

  bool _matchesSearch(VehicleTimelineEntry entry, String query) {
    final text = switch (entry) {
      FuelTimelineEntry(:final log) =>
        '${log.amountOfLitres} ${log.totalCost} ${log.currentOdometerValue}',
      OdometerTimelineEntry(:final log) => '${log.odometerValue}',
      MaintenanceTimelineEntry(:final record) =>
        '${record.category} ${record.note} ${record.cost}',
      ScheduleTimelineEntry(:final schedule) =>
        '${schedule.category} ${schedule.note}',
      DocumentTimelineEntry(:final document, :final maintenanceRecord) =>
        '${document.fileName} ${maintenanceRecord?.category ?? ''}',
    };
    return text.toLowerCase().contains(query);
  }

  String _typeLabel(AppLocalizations l10n, VehicleTimelineEntryType type) =>
      switch (type) {
        VehicleTimelineEntryType.fuel => l10n.timelineFuelFilter,
        VehicleTimelineEntryType.odometer => l10n.timelineOdometerFilter,
        VehicleTimelineEntryType.maintenance => l10n.timelineMaintenanceFilter,
        VehicleTimelineEntryType.schedule => l10n.timelineReminderFilter,
        VehicleTimelineEntryType.document => l10n.timelineDocumentFilter,
      };
}
