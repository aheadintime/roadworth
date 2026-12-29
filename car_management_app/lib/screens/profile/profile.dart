import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/providers/app_locale_provider.dart';
import 'package:car_management_app/providers/authentication/auth_providers.dart';
import 'package:car_management_app/providers/profile/profile_providers.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/providers/theme_mode_provider.dart';
import 'package:car_management_app/screens/widgets/currency_dropdown.dart';
import 'package:car_management_app/screens/profile/web_push_settings.dart';
import 'package:car_management_app/services/data_export_service.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSavingCurrency = false;
  bool _isLoggingOut = false;
  bool _isExportingData = false;
  String? _errorMessage;
  String? _exportErrorMessage;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _selectedCurrency = ref.read(defaultCurrencyProvider).trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(_selectedCurrency)) {
      _selectedCurrency = 'USD';
    }
  }

  Future<void> _saveCurrency() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSavingCurrency = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(defaultCurrencyProvider.notifier)
          .setDefaultCurrency(_selectedCurrency);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).defaultCurrencySaved),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () =>
              _errorMessage = AppLocalizations.of(context)
                  .couldNotSaveCurrency('$error'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingCurrency = false);
      }
    }
  }

  Future<void> _logOut() async {
    setState(() {
      _isLoggingOut = true;
      _errorMessage = null;
    });

    try {
      await ref.read(supabaseClientProvider).auth.signOut();
      if (mounted) {
        ref.read(authStatusProvider.notifier).unauthenticate();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    } catch (error) {
      if (mounted) {
        setState(
          () =>
              _errorMessage = AppLocalizations.of(context)
                  .couldNotLogOut('$error'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  Future<void> _setThemeMode(ThemeMode themeMode) async {
    try {
      await ref.read(themeModeProvider.notifier).setThemeMode(themeMode);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).couldNotSaveThemeMode('$error'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _exportData(DataExportFormat format) async {
    setState(() {
      _isExportingData = true;
      _exportErrorMessage = null;
    });

    try {
      final l10n = AppLocalizations.of(context);
      final file = await ref
          .read(dataExportServiceProvider)
          .export(format: format, now: DateTime.now());
      final savedFile = await FilePicker.saveFile(
        fileName: file.fileName,
        bytes: file.bytes,
        mimeType: file.mimeType,
        dialogTitle: l10n.exportDataDialogTitle,
      );
      if (savedFile != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.dataExportSaved)));
      }
    } catch (error) {
      if (mounted) {
        setState(
          () =>
              _exportErrorMessage = AppLocalizations.of(context)
                  .couldNotExportData('$error'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingData = false);
      }
    }
  }

  Future<void> _showDeleteAccountNotice() {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(l10n.deleteAccount),
          content: Text(l10n.accountDeletionUnavailable),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(
        child: AppContent(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                l10n.settings,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CurrencyDropdown(
                      key: const ValueKey('profile-default-currency'),
                      value: _selectedCurrency,
                      label: l10n.defaultCurrency,
                      helperText: l10n.defaultCurrencyHint,
                      enabled: !_isSavingCurrency,
                      onChanged: (currency) {
                        if (currency != null) {
                          setState(() => _selectedCurrency = currency);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      key: const ValueKey('profile-save-currency'),
                      onPressed: _isSavingCurrency ? null : _saveCurrency,
                      child: _isSavingCurrency
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.saveCurrency),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.appearance,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ThemeMode>(
                key: const ValueKey('profile-theme-mode'),
                initialValue: themeMode,
                decoration: InputDecoration(
                  labelText: l10n.themeModeLabel,
                  helperText: l10n.themeModeDescription,
                  prefixIcon: const Icon(Icons.contrast_outlined),
                ),
                items: [
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text(l10n.themeModeSystem),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text(l10n.themeModeLight),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text(l10n.themeModeDark),
                  ),
                ],
                onChanged: (mode) {
                  if (mode != null) {
                    _setThemeMode(mode);
                  }
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                key: const ValueKey('profile-app-language'),
                initialValue:
                    (ref.watch(appLocaleProvider) ??
                            Localizations.localeOf(context))
                        .languageCode,
                decoration: InputDecoration(
                  labelText: l10n.appLanguage,
                  prefixIcon: const Icon(Icons.language),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'en',
                    child: Text(l10n.languageEnglish),
                  ),
                  DropdownMenuItem(
                    value: 'it',
                    child: Text(l10n.languageItalian),
                  ),
                ],
                onChanged: (languageCode) {
                  if (languageCode != null) {
                    Future<void>.delayed(Duration.zero, () {
                      if (mounted) {
                        ref
                            .read(appLocaleProvider.notifier)
                            .setLocale(Locale(languageCode));
                      }
                    });
                  }
                },
              ),
              const WebPushSettings(),
              const SizedBox(height: 24),
              Text(
                l10n.dataExportTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(l10n.dataExportDescription),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('profile-export-json'),
                    onPressed: _isExportingData
                        ? null
                        : () => _exportData(DataExportFormat.json),
                    icon: const Icon(Icons.data_object),
                    label: Text(l10n.exportDataJson),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('profile-export-csv'),
                    onPressed: _isExportingData
                        ? null
                        : () => _exportData(DataExportFormat.csv),
                    icon: const Icon(Icons.table_chart_outlined),
                    label: Text(l10n.exportDataCsv),
                  ),
                ],
              ),
              if (_isExportingData) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(l10n.exportingData),
                  ],
                ),
              ],
              if (_exportErrorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _exportErrorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 32),
              OutlinedButton.icon(
                key: const ValueKey('profile-logout'),
                onPressed: _isLoggingOut ? null : _logOut,
                icon: const Icon(Icons.logout),
                label: Text(_isLoggingOut ? l10n.loggingOut : l10n.logOut),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                key: const ValueKey('profile-delete-account'),
                onPressed: _showDeleteAccountNotice,
                icon: const Icon(Icons.delete_forever),
                label: Text(l10n.deleteAccount),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
