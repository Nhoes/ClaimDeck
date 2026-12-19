import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection_container.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/app_preferences.dart';
import '../widgets/settings_widgets.dart';

/// Appearance, notifications, language and storage.
class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appSettingsTitle)),
      body: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
        builder: (context, prefs) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _AppearanceSection(mode: prefs.themeMode),
            _NotificationSection(prefs: prefs),
            _LanguageSection(code: prefs.localeCode),
            const _StorageSection(),
          ],
        ),
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection({required this.mode});
  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsGroup(
      title: l10n.appearance,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_rounded),
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded),
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (s) =>
                  context.read<AppPreferencesCubit>().setThemeMode(s.first),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationSection extends StatelessWidget {
  const _NotificationSection({required this.prefs});
  final AppPreferencesState prefs;

  Future<void> _toggle(BuildContext context, bool value) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await context.read<AppPreferencesCubit>().setRemindersEnabled(
          value,
          title: l10n.reminderTitle,
          body: l10n.reminderBody(ApiConstants.gameName),
        );
    if (!ok) {
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.notificationPermissionDenied),
        action: SnackBarAction(
          label: l10n.open,
          onPressed: () =>
              AppSettings.openAppSettings(type: AppSettingsType.notification),
        ),
      ));
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<AppPreferencesCubit>();
    final picked =
        await showTimePicker(context: context, initialTime: prefs.reminderTime);
    if (picked == null) return;
    await cubit.setReminderTime(
      picked,
      title: l10n.reminderTitle,
      body: l10n.reminderBody(ApiConstants.gameName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SettingsGroup(
      title: l10n.notifications,
      children: [
        SwitchListTile(
          shape: const RoundedRectangleBorder(),
          secondary: const SettingsIcon(Icons.notifications_active_rounded,
              color: AppColors.goldDeep),
          title: Text(l10n.dailyReminder,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(l10n.dailyReminderSubtitle),
          value: prefs.remindersEnabled,
          onChanged: (v) => _toggle(context, v),
        ),
        SettingsTile(
          icon: Icons.schedule_rounded,
          color: scheme.primary,
          title: l10n.reminderTime,
          trailing: Text(
            prefs.reminderTime.format(context),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: prefs.remindersEnabled
                  ? scheme.primary
                  : scheme.onSurfaceVariant,
            ),
          ),
          onTap: prefs.remindersEnabled ? () => _pickTime(context) : null,
        ),
        SettingsTile(
          icon: Icons.settings_applications_rounded,
          color: scheme.tertiary,
          title: l10n.systemNotificationSettings,
          subtitle: l10n.systemNotificationSettingsSubtitle,
          onTap: () =>
              AppSettings.openAppSettings(type: AppSettingsType.notification),
        ),
      ],
    );
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.code});
  final String? code;

  /// Each language is shown in its own script.
  static const Map<String, String> _names = {
    'en': 'English',
    'km': 'ខ្មែរ (Khmer)'
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<AppPreferencesCubit>();
    final options = <String?>[
      null,
      ...AppLocalizations.supportedLocales.map((l) => l.languageCode)
    ];
    return SettingsGroup(
      title: l10n.language,
      children: [
        RadioGroup<String?>(
          groupValue: code,
          onChanged: cubit.setLocale,
          child: Column(
            children: [
              for (final option in options)
                RadioListTile<String?>(
                  shape: const RoundedRectangleBorder(),
                  value: option,
                  title: Text(option == null
                      ? l10n.languageSystem
                      : _names[option] ?? option),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StorageSection extends StatefulWidget {
  const _StorageSection();

  @override
  State<_StorageSection> createState() => _StorageSectionState();
}

class _StorageSectionState extends State<_StorageSection> {
  final _storage = sl<StorageService>();
  int? _bytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  Future<void> _measure() async {
    final bytes = await _storage.cacheSizeBytes();
    if (mounted) setState(() => _bytes = bytes);
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _clear() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!await _confirm(
        l10n.clearCacheConfirmTitle, l10n.clearCacheConfirmBody, l10n.clear)) {
      return;
    }
    setState(() => _busy = true);
    await _storage.clearCache();
    await _measure();
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.showSnackBar(SnackBar(content: Text(l10n.cacheCleared)));
  }

  Future<void> _reset() async {
    final l10n = context.l10n;
    final cubit = context.read<AppPreferencesCubit>();
    if (!await _confirm(
        l10n.resetPreferences, l10n.resetConfirmBody, l10n.reset)) {
      return;
    }
    await cubit.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SettingsGroup(
      title: l10n.storage,
      children: [
        SettingsTile(
          icon: Icons.sd_storage_rounded,
          color: scheme.primary,
          title: l10n.cacheSize,
          trailing: _bytes == null
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(StorageService.format(_bytes!),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        SettingsTile(
          icon: Icons.cleaning_services_rounded,
          color: AppColors.goldDeep,
          title: l10n.clearCache,
          trailing: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : null,
          onTap: _busy ? null : _clear,
        ),
        SettingsTile(
          icon: Icons.restart_alt_rounded,
          color: scheme.error,
          title: l10n.resetPreferences,
          subtitle: l10n.resetPreferencesSubtitle,
          onTap: _reset,
        ),
      ],
    );
  }
}
