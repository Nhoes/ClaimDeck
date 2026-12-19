/// Build-time app configuration. Values come from `--dart-define-from-file=.env`.
///
/// Every default below is a placeholder until the real value is confirmed.
class AppConfig {
  AppConfig._();

  static const String appName = 'Claim Deck';

  /// Public HTTPS privacy policy page. Placeholder until provided.
  static const String privacyPolicyUrl =
      String.fromEnvironment('PRIVACY_POLICY_URL');

  /// "More apps" destination, e.g. your Google Play developer page.
  static const String moreAppsUrl = String.fromEnvironment(
    'MORE_APPS_URL',
    defaultValue: 'https://play.google.com/store/apps/developer?id=ClaimInMe',
  );

  /// Android application id, used for the Play Store listing link.
  static const String androidPackageId = 'com.claiminme.claimdeck';

  /// Numeric App Store id (needed on iOS for rating + update links).
  static const String appStoreId = String.fromEnvironment('APP_STORE_ID');

  /// Ads can be hidden with `--dart-define=ADS_ENABLED=false`, e.g. for
  /// store screenshots.
  static const bool adsEnabled =
      bool.fromEnvironment('ADS_ENABLED', defaultValue: true);

  static Uri? get privacyPolicyUri => _https(privacyPolicyUrl);
  static Uri? get moreAppsUri => _https(moreAppsUrl);

  static Uri? _https(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }
}
