import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/screens/vehicle_detail/vehicle_detail.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationListScreen extends ConsumerWidget {
  const NotificationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifications = ref.watch(notificationListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(notificationListProvider),
            tooltip: l10n.refreshNotifications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: notifications.when(
        data: (items) => items.isEmpty
            ? _EmptyNotifications()
            : AppContent(
                maxWidth: 880,
                child: ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) => _NotificationTile(
                    notification: items[index],
                    onTap: () => _openNotification(context, ref, items[index]),
                  ),
                ),
              ),
        error: (error, stackTrace) => _NotificationListError(
          error: error,
          onRetry: () => ref.invalidate(notificationListProvider),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _openNotification(
    BuildContext context,
    WidgetRef ref,
    NotificationDeliveryDto notification,
  ) async {
    if (notification.isUnread) {
      try {
        await ref
            .read(notificationRepositoryProvider)
            .markAsRead(notification.id);
        ref.invalidate(notificationListProvider);
        ref.invalidate(unreadNotificationCountProvider);
      } catch (error) {
        if (context.mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.notificationActionFailed('$error'))),
          );
        }
        return;
      }
    }

    if (!context.mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            VehicleDetailScreen(vehicleId: notification.vehicleId),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final NotificationDeliveryDto notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = notification.maintenanceCategory?.trim();
    final title = switch (notification.kind) {
      NotificationKind.maintenanceDue => l10n.notificationMaintenanceTitle(
        category == null || category.isEmpty ? l10n.maintenanceTab : category,
      ),
      NotificationKind.odometerInactive => l10n.notificationOdometerTitle,
    };
    final body = switch (notification.kind) {
      NotificationKind.maintenanceDue => l10n.notificationMaintenanceBody(
        notification.vehicleName,
      ),
      NotificationKind.odometerInactive => l10n.notificationOdometerBody(
        notification.vehicleName,
      ),
    };
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(notification.sentAt.toLocal());

    return Card(
      child: ListTile(
        leading: Badge(
          isLabelVisible: notification.isUnread,
          smallSize: 8,
          child: Icon(
            notification.kind == NotificationKind.maintenanceDue
                ? Icons.build_outlined
                : Icons.speed,
          ),
        ),
        title: Text(
          title,
          style: notification.isUnread
              ? const TextStyle(fontWeight: FontWeight.bold)
              : null,
        ),
        subtitle: Text('$body\n$date'),
        isThreeLine: true,
        onTap: onTap,
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_none_outlined, size: 48),
            const SizedBox(height: 12),
            Text(l10n.noNotifications),
            const SizedBox(height: 4),
            Text(l10n.notificationsEmptyHint, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _NotificationListError extends StatelessWidget {
  const _NotificationListError({required this.error, required this.onRetry});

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
            const SizedBox(height: 8),
            Text(l10n.couldNotLoadNotifications),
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
