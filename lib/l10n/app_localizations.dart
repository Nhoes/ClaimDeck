import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Claim Deck'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily rewards'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh {game} gifts, ready to claim'**
  String homeSubtitle(String game);

  /// No description provided for @featuredLabel.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S TOP REWARD'**
  String get featuredLabel;

  /// No description provided for @statAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statAvailable;

  /// No description provided for @statClaimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get statClaimed;

  /// No description provided for @statDrops.
  ///
  /// In en, this message translates to:
  /// **'Today\'s drops'**
  String get statDrops;

  /// No description provided for @latestRewards.
  ///
  /// In en, this message translates to:
  /// **'Latest rewards'**
  String get latestRewards;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @moreRewards.
  ///
  /// In en, this message translates to:
  /// **'More rewards'**
  String get moreRewards;

  /// No description provided for @claimReward.
  ///
  /// In en, this message translates to:
  /// **'Claim reward'**
  String get claimReward;

  /// No description provided for @openAgain.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get openAgain;

  /// No description provided for @claiming.
  ///
  /// In en, this message translates to:
  /// **'Claiming…'**
  String get claiming;

  /// No description provided for @claimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get claimed;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get badgeNew;

  /// No description provided for @badgePopular.
  ///
  /// In en, this message translates to:
  /// **'POPULAR'**
  String get badgePopular;

  /// No description provided for @viewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get viewsLabel;

  /// No description provided for @sharesLabel.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get sharesLabel;

  /// No description provided for @leftDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{d}d {h}h left'**
  String leftDaysHours(int d, int h);

  /// No description provided for @leftHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m left'**
  String leftHoursMinutes(int h, int m);

  /// No description provided for @leftMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m}m left'**
  String leftMinutes(int m);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{h}h ago'**
  String hoursAgo(int h);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{m}m ago'**
  String minutesAgo(int m);

  /// No description provided for @rewardDetails.
  ///
  /// In en, this message translates to:
  /// **'Reward details'**
  String get rewardDetails;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'Grab this free {game} reward: {title}\n{link}\n\nFind more daily gifts with Claim Deck.'**
  String shareMessage(String game, String title, String link);

  /// No description provided for @claimSuccess.
  ///
  /// In en, this message translates to:
  /// **'Reward claimed! Opening {game}…'**
  String claimSuccess(String game);

  /// No description provided for @openLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the reward link.'**
  String get openLinkFailed;

  /// No description provided for @rewardExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This reward has expired. Check the latest rewards for new gifts.'**
  String get rewardExpiredMessage;

  /// No description provided for @howToClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'How to claim'**
  String get howToClaimTitle;

  /// No description provided for @howToStep1.
  ///
  /// In en, this message translates to:
  /// **'Tap Claim reward.'**
  String get howToStep1;

  /// No description provided for @howToStep2.
  ///
  /// In en, this message translates to:
  /// **'{game} opens and adds the gift to your account.'**
  String howToStep2(String game);

  /// No description provided for @howToStep3.
  ///
  /// In en, this message translates to:
  /// **'Gifts expire, so claim them early.'**
  String get howToStep3;

  /// No description provided for @rateCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Claim Deck?'**
  String get rateCardTitle;

  /// No description provided for @rateCardBody.
  ///
  /// In en, this message translates to:
  /// **'A quick rating helps us keep the rewards coming.'**
  String get rateCardBody;

  /// No description provided for @rateNow.
  ///
  /// In en, this message translates to:
  /// **'Rate now'**
  String get rateNow;

  /// No description provided for @infoType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get infoType;

  /// No description provided for @infoAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get infoAmount;

  /// No description provided for @infoReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get infoReleased;

  /// No description provided for @infoExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get infoExpires;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No rewards claimed} =1{1 reward claimed} other{{count} rewards claimed}}'**
  String historyCount(int count);

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No claimed rewards yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Rewards you claim will show up here.'**
  String get historyEmptyBody;

  /// No description provided for @browseRewards.
  ///
  /// In en, this message translates to:
  /// **'Browse rewards'**
  String get browseRewards;

  /// No description provided for @emptyRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'No rewards right now'**
  String get emptyRewardsTitle;

  /// No description provided for @emptyRewardsBody.
  ///
  /// In en, this message translates to:
  /// **'New gifts drop every day. Pull down to refresh.'**
  String get emptyRewardsBody;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more rewards.'**
  String get loadMoreFailed;

  /// No description provided for @connectError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the server.'**
  String get connectError;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get sectionSupport;

  /// No description provided for @settingsItem.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsItem;

  /// No description provided for @settingsItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance, notifications, language, storage'**
  String get settingsItemSubtitle;

  /// No description provided for @moreApps.
  ///
  /// In en, this message translates to:
  /// **'More apps'**
  String get moreApps;

  /// No description provided for @moreAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore our other apps'**
  String get moreAppsSubtitle;

  /// No description provided for @checkUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for update'**
  String get checkUpdate;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String versionLabel(String version, String build);

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate this app'**
  String get rateApp;

  /// No description provided for @rateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you think'**
  String get rateAppSubtitle;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How we handle your data'**
  String get privacyPolicySubtitle;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Claim Deck is an independent companion app. It is not affiliated with or endorsed by the makers of {game}.'**
  String disclaimer(String game);

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get updateChecking;

  /// No description provided for @updateNone.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the latest version.'**
  String get updateNone;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'A new version of Claim Deck is ready with fixes and improvements.'**
  String get updateAvailableBody;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Please update to keep claiming rewards.'**
  String get updateRequiredBody;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacy;

  /// No description provided for @adPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change how ads may use your data'**
  String get adPrivacySubtitle;

  /// No description provided for @adPrivacyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open ad privacy choices. Please try again.'**
  String get adPrivacyFailed;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates. Try again later.'**
  String get updateCheckFailed;

  /// No description provided for @linkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This link isn\'t available yet.'**
  String get linkUnavailable;

  /// No description provided for @appSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettingsTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @dailyReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get a nudge when it\'s time to claim'**
  String get dailyReminderSubtitle;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @systemNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'System notification settings'**
  String get systemNotificationSettings;

  /// No description provided for @systemNotificationSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage permissions in your device settings'**
  String get systemNotificationSettingsSubtitle;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Enable them in system settings.'**
  String get notificationPermissionDenied;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily rewards are here 🎁'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'New {game} gifts are waiting. Claim them before they expire!'**
  String reminderBody(String game);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @cacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cached images and data'**
  String get cacheSize;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @clearCacheConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cache?'**
  String get clearCacheConfirmTitle;

  /// No description provided for @clearCacheConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Downloaded images will be removed. They\'ll load again when needed.'**
  String get clearCacheConfirmBody;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @resetPreferences.
  ///
  /// In en, this message translates to:
  /// **'Reset preferences'**
  String get resetPreferences;

  /// No description provided for @resetPreferencesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore default appearance, language and reminders'**
  String get resetPreferencesSubtitle;

  /// No description provided for @resetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This resets appearance, language and reminder settings on this device.'**
  String get resetConfirmBody;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
