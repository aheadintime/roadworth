import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/providers/app_locale_provider.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _webPushPublicKey = String.fromEnvironment('WEB_PUSH_VAPID_PUBLIC_KEY');

class WebPushSettings extends ConsumerStatefulWidget {
  const WebPushSettings({super.key});

  @override
  ConsumerState<WebPushSettings> createState() => _WebPushSettingsState();
}

class _WebPushSettingsState extends ConsumerState<WebPushSettings> {
  bool _isUpdating = false;
  String? _errorMessage;

  Future<void> _enableNotifications() async {
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });

    try {
      final locale =
          ref.read(appLocaleProvider)?.languageCode ??
          Localizations.localeOf(context).languageCode;
      final subscription = await ref
          .read(webPushServiceProvider)
          .subscribe(_webPushPublicKey);
      final keys = subscription['keys'] as Map<String, dynamic>;
      final client = ref.read(supabaseClientProvider);
      final user = client.auth.currentUser;
      if (user == null) {
        throw StateError('Sign in before enabling web notifications.');
      }
      await client.from('web_push_subscriptions').upsert({
        'owner_id': user.id,
        'endpoint': subscription['endpoint'],
        'p256dh': keys['p256dh'],
        'auth': keys['auth'],
        'language_code': locale == 'it' ? 'it' : 'en',
      }, onConflict: 'endpoint');
      ref.invalidate(webPushSubscriptionProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).webPushEnabled)),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () =>
              _errorMessage = AppLocalizations.of(context)
                  .webPushActionFailed('$error'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _disableNotifications(Map<String, dynamic> subscription) async {
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });

    try {
      await ref.read(webPushServiceProvider).unsubscribe();
      await ref
          .read(supabaseClientProvider)
          .from('web_push_subscriptions')
          .delete()
          .eq('endpoint', subscription['endpoint'] as String);
      ref.invalidate(webPushSubscriptionProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).webPushDisabled)),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () =>
              _errorMessage = AppLocalizations.of(context)
                  .webPushActionFailed('$error'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(webPushServiceProvider);
    if (!service.isSupported || _webPushPublicKey.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final subscription = ref.watch(webPushSubscriptionProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: subscription.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Text(
              l10n.webPushActionFailed('$error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            data: (currentSubscription) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.webPushNotificationsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(l10n.webPushNotificationsDescription),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _isUpdating
                      ? null
                      : currentSubscription == null
                      ? _enableNotifications
                      : () => _disableNotifications(currentSubscription),
                  child: _isUpdating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          currentSubscription == null
                              ? l10n.enableWebPushNotifications
                              : l10n.disableWebPushNotifications,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
