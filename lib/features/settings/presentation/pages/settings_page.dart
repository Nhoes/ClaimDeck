import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/services/link_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection_container.dart';
import '../../../ads/ads_service.dart';
import '../../data/update_repository.dart';
import '../update_prompt.dart';
import '../widgets/settings_widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _open(BuildContext context, Uri? uri,
      {bool inApp = false}) async {
    final messenger = ScaffoldMessenger.of(context);
    final unavailable = context.l10n.linkUnavailable;
    final links = sl<LinkService>();
    final ok = uri != null &&
        (inApp ? await links.openInApp(uri) : await links.openExternal(uri));
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(unavailable)));
  }

  Future<void> _rate(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final unavailable = context.l10n.linkUnavailable;
    if (!await sl<LinkService>().openStoreListing()) {
      messenger.showSnackBar(SnackBar(content: Text(unavailable)));
    }
  }

  Future<void> _adPrivacy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final unavailable = context.l10n.adPrivacyFailed;
    if (!await sl<AdsService>().showPrivacyOptions()) {
      messenger.showSnackBar(SnackBar(content: Text(unavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final updates = sl<UpdateRepository>();
    final ads = sl<AdsService>();

    return ListenableBuilder(
      listenable: ads,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _AppCard(
                version:
                    l10n.versionLabel(updates.version, updates.buildNumber)),
            SettingsGroup(
              title: l10n.sectionGeneral,
              children: [
                SettingsTile(
                  icon: Icons.tune_rounded,
                  color: scheme.primary,
                  title: l10n.settingsItem,
                  subtitle: l10n.settingsItemSubtitle,
                  onTap: () => context.push(AppRoutes.appSettings),
                ),
                SettingsTile(
                  icon: Icons.apps_rounded,
                  color: scheme.tertiary,
                  title: l10n.moreApps,
                  subtitle: l10n.moreAppsSubtitle,
                  onTap: () => _open(context, AppConfig.moreAppsUri),
                ),
                SettingsTile(
                  icon: Icons.system_update_rounded,
                  color: AppColors.success,
                  title: l10n.checkUpdate,
                  subtitle:
                      l10n.versionLabel(updates.version, updates.buildNumber),
                  onTap: () => checkForUpdate(context),
                ),
              ],
            ),
            SettingsGroup(
              title: l10n.sectionSupport,
              children: [
                SettingsTile(
                  icon: Icons.star_rounded,
                  color: AppColors.goldDeep,
                  title: l10n.rateApp,
                  subtitle: l10n.rateAppSubtitle,
                  onTap: () => _rate(context),
                ),
                SettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  color: AppColors.indigo,
                  title: l10n.privacyPolicy,
                  subtitle: l10n.privacyPolicySubtitle,
                  onTap: () =>
                      _open(context, AppConfig.privacyPolicyUri, inApp: true),
                ),
                if (ads.privacyOptionsRequired)
                  SettingsTile(
                    icon: Icons.ads_click_rounded,
                    color: scheme.tertiary,
                    title: l10n.adPrivacy,
                    subtitle: l10n.adPrivacySubtitle,
                    onTap: () => _adPrivacy(context),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.disclaimer(ApiConstants.gameName),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard({required this.version});
  final String version;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset('assets/images/logo.png', width: 56, height: 56),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.appName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(version,
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.75))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
