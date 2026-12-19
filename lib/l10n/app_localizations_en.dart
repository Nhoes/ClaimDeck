// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Claim Deck';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeTitle => 'Daily rewards';

  @override
  String homeSubtitle(String game) {
    return 'Fresh $game gifts, ready to claim';
  }

  @override
  String get featuredLabel => 'TODAY\'S TOP REWARD';

  @override
  String get statAvailable => 'Available';

  @override
  String get statClaimed => 'Claimed';

  @override
  String get statDrops => 'Today\'s drops';

  @override
  String get latestRewards => 'Latest rewards';

  @override
  String get seeAll => 'See all';

  @override
  String get moreRewards => 'More rewards';

  @override
  String get claimReward => 'Claim reward';

  @override
  String get openAgain => 'Open again';

  @override
  String get claiming => 'Claiming…';

  @override
  String get claimed => 'Claimed';

  @override
  String get expired => 'Expired';

  @override
  String get badgeNew => 'NEW';

  @override
  String get badgePopular => 'POPULAR';

  @override
  String get viewsLabel => 'Views';

  @override
  String get sharesLabel => 'Shares';

  @override
  String leftDaysHours(int d, int h) {
    return '${d}d ${h}h left';
  }

  @override
  String leftHoursMinutes(int h, int m) {
    return '${h}h ${m}m left';
  }

  @override
  String leftMinutes(int m) {
    return '${m}m left';
  }

  @override
  String get justNow => 'Just now';

  @override
  String hoursAgo(int h) {
    return '${h}h ago';
  }

  @override
  String minutesAgo(int m) {
    return '${m}m ago';
  }

  @override
  String get rewardDetails => 'Reward details';

  @override
  String get share => 'Share';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String shareMessage(String game, String title, String link) {
    return 'Grab this free $game reward: $title\n$link\n\nFind more daily gifts with Claim Deck.';
  }

  @override
  String claimSuccess(String game) {
    return 'Reward claimed! Opening $game…';
  }

  @override
  String get openLinkFailed => 'Couldn\'t open the reward link.';

  @override
  String get rewardExpiredMessage =>
      'This reward has expired. Check the latest rewards for new gifts.';

  @override
  String get howToClaimTitle => 'How to claim';

  @override
  String get howToStep1 => 'Tap Claim reward.';

  @override
  String howToStep2(String game) {
    return '$game opens and adds the gift to your account.';
  }

  @override
  String get howToStep3 => 'Gifts expire, so claim them early.';

  @override
  String get rateCardTitle => 'Enjoying Claim Deck?';

  @override
  String get rateCardBody => 'A quick rating helps us keep the rewards coming.';

  @override
  String get rateNow => 'Rate now';

  @override
  String get infoType => 'Type';

  @override
  String get infoAmount => 'Amount';

  @override
  String get infoReleased => 'Released';

  @override
  String get infoExpires => 'Expires';

  @override
  String get historyTitle => 'History';

  @override
  String historyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rewards claimed',
      one: '1 reward claimed',
      zero: 'No rewards claimed',
    );
    return '$_temp0';
  }

  @override
  String get historyEmptyTitle => 'No claimed rewards yet';

  @override
  String get historyEmptyBody => 'Rewards you claim will show up here.';

  @override
  String get browseRewards => 'Browse rewards';

  @override
  String get emptyRewardsTitle => 'No rewards right now';

  @override
  String get emptyRewardsBody =>
      'New gifts drop every day. Pull down to refresh.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String get retry => 'Try again';

  @override
  String get loadMoreFailed => 'Couldn\'t load more rewards.';

  @override
  String get connectError => 'We couldn\'t reach the server.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionSupport => 'Support';

  @override
  String get settingsItem => 'Settings';

  @override
  String get settingsItemSubtitle =>
      'Appearance, notifications, language, storage';

  @override
  String get moreApps => 'More apps';

  @override
  String get moreAppsSubtitle => 'Explore our other apps';

  @override
  String get checkUpdate => 'Check for update';

  @override
  String versionLabel(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get rateApp => 'Rate this app';

  @override
  String get rateAppSubtitle => 'Tell us what you think';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'How we handle your data';

  @override
  String disclaimer(String game) {
    return 'Claim Deck is an independent companion app. It is not affiliated with or endorsed by the makers of $game.';
  }

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String get updateNone => 'You\'re on the latest version.';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String get updateAvailableBody =>
      'A new version of Claim Deck is ready with fixes and improvements.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. Please update to keep claiming rewards.';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get adPrivacySubtitle => 'Change how ads may use your data';

  @override
  String get adPrivacyFailed =>
      'Couldn\'t open ad privacy choices. Please try again.';

  @override
  String get updateNow => 'Update';

  @override
  String get later => 'Later';

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Try again later.';

  @override
  String get linkUnavailable => 'This link isn\'t available yet.';

  @override
  String get appSettingsTitle => 'App settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get notifications => 'Notifications';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get dailyReminderSubtitle => 'Get a nudge when it\'s time to claim';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get systemNotificationSettings => 'System notification settings';

  @override
  String get systemNotificationSettingsSubtitle =>
      'Manage permissions in your device settings';

  @override
  String get notificationPermissionDenied =>
      'Notifications are blocked. Enable them in system settings.';

  @override
  String get reminderTitle => 'Your daily rewards are here 🎁';

  @override
  String reminderBody(String game) {
    return 'New $game gifts are waiting. Claim them before they expire!';
  }

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get storage => 'Storage';

  @override
  String get cacheSize => 'Cached images and data';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearCacheConfirmTitle => 'Clear cache?';

  @override
  String get clearCacheConfirmBody =>
      'Downloaded images will be removed. They\'ll load again when needed.';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get resetPreferences => 'Reset preferences';

  @override
  String get resetPreferencesSubtitle =>
      'Restore default appearance, language and reminders';

  @override
  String get resetConfirmBody =>
      'This resets appearance, language and reminder settings on this device.';

  @override
  String get reset => 'Reset';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String get open => 'Open';
}
