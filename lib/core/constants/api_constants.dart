/// Endpoints of the claiminme API, scoped to one game.
///
/// Every route is `/api/v1/{game-slug}/...`. Base URL and slug can be overridden
/// at build time with `--dart-define` (see `.env.example`).
class ApiConstants {
  ApiConstants._();

  static const String productionBaseUrl = 'https://claiminme.com';
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isEmpty) return productionBaseUrl;
    return _envBaseUrl.endsWith('/')
        ? _envBaseUrl.substring(0, _envBaseUrl.length - 1)
        : _envBaseUrl;
  }

  static const String gameSlug = String.fromEnvironment(
    'GAME_SLUG',
    defaultValue: 'match-master',
  );

  static const String gameName = 'Match Masters';

  static String get _prefix => '/api/v1/$gameSlug';

  // Public
  static String registerDevice() => '$_prefix/users/register-device';

  // Device-Authorization
  static String deviceVersion() => '$_prefix/users/device/version';
  static String dailyPosts() => '$_prefix/posts/daily';
  static String posts() => '$_prefix/posts';
  static String claimedHistory() => '$_prefix/posts/claimed-history';
  static String claimPost(int id) => '$_prefix/posts/$id/claim';
  static String sharePost(int id) => '$_prefix/posts/$id/share';
  static String viewPost(int id) => '$_prefix/posts/$id/view';

  // Headers
  static const String deviceAuthHeader = 'Device-Authorization';

  // Local storage keys
  static const String prefDeviceUuid = 'device_uuid';
  static const String prefDeviceToken = 'device_token';
  static const String prefDeviceSettings = 'device_settings';

  static const int pageSize = 15;
  static const Duration networkTimeout = Duration(seconds: 20);
}
