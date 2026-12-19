// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appName => 'Claim Deck';

  @override
  String get navHome => 'ទំព័រដើម';

  @override
  String get navHistory => 'ប្រវត្តិ';

  @override
  String get navSettings => 'ការកំណត់';

  @override
  String get homeTitle => 'រង្វាន់ប្រចាំថ្ងៃ';

  @override
  String homeSubtitle(String game) {
    return 'អំណោយ $game ថ្មីៗ រួចរាល់សម្រាប់ទាមទារ';
  }

  @override
  String get featuredLabel => 'រង្វាន់ពិសេសថ្ងៃនេះ';

  @override
  String get statAvailable => 'អាចទាមទារ';

  @override
  String get statClaimed => 'បានទាមទារ';

  @override
  String get statDrops => 'ថ្មីថ្ងៃនេះ';

  @override
  String get latestRewards => 'រង្វាន់ចុងក្រោយ';

  @override
  String get seeAll => 'មើលទាំងអស់';

  @override
  String get moreRewards => 'រង្វាន់បន្ថែម';

  @override
  String get claimReward => 'ទាមទាររង្វាន់';

  @override
  String get openAgain => 'បើកម្តងទៀត';

  @override
  String get claiming => 'កំពុងទាមទារ…';

  @override
  String get claimed => 'បានទាមទារ';

  @override
  String get expired => 'ផុតកំណត់';

  @override
  String get badgeNew => 'ថ្មី';

  @override
  String get badgePopular => 'ពេញនិយម';

  @override
  String get viewsLabel => 'ការមើល';

  @override
  String get sharesLabel => 'ការចែករំលែក';

  @override
  String leftDaysHours(int d, int h) {
    return 'នៅសល់ $dថ្ងៃ $hម៉ោង';
  }

  @override
  String leftHoursMinutes(int h, int m) {
    return 'នៅសល់ $hម៉ោង $mនាទី';
  }

  @override
  String leftMinutes(int m) {
    return 'នៅសល់ $mនាទី';
  }

  @override
  String get justNow => 'ទើបតែឥឡូវ';

  @override
  String hoursAgo(int h) {
    return '$hម៉ោងមុន';
  }

  @override
  String minutesAgo(int m) {
    return '$mនាទីមុន';
  }

  @override
  String get rewardDetails => 'ព័ត៌មានរង្វាន់';

  @override
  String get share => 'ចែករំលែក';

  @override
  String get copyLink => 'ចម្លងតំណ';

  @override
  String get linkCopied => 'បានចម្លងតំណ';

  @override
  String shareMessage(String game, String title, String link) {
    return 'យករង្វាន់ $game ឥតគិតថ្លៃនេះ៖ $title\n$link\n\nស្វែងរកអំណោយប្រចាំថ្ងៃបន្ថែមជាមួយ Claim Deck។';
  }

  @override
  String claimSuccess(String game) {
    return 'បានទាមទាររង្វាន់! កំពុងបើក $game…';
  }

  @override
  String get openLinkFailed => 'មិនអាចបើកតំណរង្វាន់បានទេ។';

  @override
  String get rewardExpiredMessage =>
      'រង្វាន់នេះបានផុតកំណត់ហើយ។ សូមមើលរង្វាន់ចុងក្រោយសម្រាប់អំណោយថ្មី។';

  @override
  String get howToClaimTitle => 'របៀបទាមទារ';

  @override
  String get howToStep1 => 'ចុច ទាមទាររង្វាន់។';

  @override
  String howToStep2(String game) {
    return '$game នឹងបើក ហើយបន្ថែមអំណោយទៅគណនីរបស់អ្នក។';
  }

  @override
  String get howToStep3 => 'អំណោយមានថ្ងៃផុតកំណត់ ដូច្នេះសូមទាមទារឱ្យបានឆាប់។';

  @override
  String get rateCardTitle => 'ពេញចិត្ត Claim Deck ទេ?';

  @override
  String get rateCardBody => 'ការវាយតម្លៃខ្លីៗជួយយើងបន្តផ្តល់រង្វាន់។';

  @override
  String get rateNow => 'វាយតម្លៃឥឡូវ';

  @override
  String get infoType => 'ប្រភេទ';

  @override
  String get infoAmount => 'ចំនួន';

  @override
  String get infoReleased => 'ចេញផ្សាយ';

  @override
  String get infoExpires => 'ផុតកំណត់';

  @override
  String get historyTitle => 'ប្រវត្តិ';

  @override
  String historyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'បានទាមទាររង្វាន់ $count',
      zero: 'មិនទាន់ទាមទាររង្វាន់',
    );
    return '$_temp0';
  }

  @override
  String get historyEmptyTitle => 'មិនទាន់មានរង្វាន់ដែលបានទាមទារ';

  @override
  String get historyEmptyBody => 'រង្វាន់ដែលអ្នកទាមទារនឹងបង្ហាញនៅទីនេះ។';

  @override
  String get browseRewards => 'មើលរង្វាន់';

  @override
  String get emptyRewardsTitle => 'មិនមានរង្វាន់ពេលនេះទេ';

  @override
  String get emptyRewardsBody =>
      'អំណោយថ្មីចេញរៀងរាល់ថ្ងៃ។ ទាញចុះដើម្បីផ្ទុកឡើងវិញ។';

  @override
  String get errorTitle => 'មានបញ្ហាកើតឡើង';

  @override
  String get errorNetwork =>
      'គ្មានអ៊ីនធឺណិត។ សូមពិនិត្យបណ្តាញ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get retry => 'ព្យាយាមម្តងទៀត';

  @override
  String get loadMoreFailed => 'មិនអាចផ្ទុករង្វាន់បន្ថែមបានទេ។';

  @override
  String get connectError => 'យើងមិនអាចភ្ជាប់ទៅម៉ាស៊ីនមេបានទេ។';

  @override
  String get settingsTitle => 'ការកំណត់';

  @override
  String get sectionGeneral => 'ទូទៅ';

  @override
  String get sectionSupport => 'ជំនួយ';

  @override
  String get settingsItem => 'ការកំណត់';

  @override
  String get settingsItemSubtitle => 'រូបរាង ការជូនដំណឹង ភាសា ទំហំផ្ទុក';

  @override
  String get moreApps => 'កម្មវិធីផ្សេងទៀត';

  @override
  String get moreAppsSubtitle => 'ស្វែងរកកម្មវិធីផ្សេងទៀតរបស់យើង';

  @override
  String get checkUpdate => 'ពិនិត្យការអាប់ដេត';

  @override
  String versionLabel(String version, String build) {
    return 'កំណែ $version ($build)';
  }

  @override
  String get rateApp => 'វាយតម្លៃកម្មវិធីនេះ';

  @override
  String get rateAppSubtitle => 'ប្រាប់យើងពីគំនិតរបស់អ្នក';

  @override
  String get privacyPolicy => 'គោលការណ៍ឯកជនភាព';

  @override
  String get privacyPolicySubtitle => 'របៀបដែលយើងគ្រប់គ្រងទិន្នន័យរបស់អ្នក';

  @override
  String disclaimer(String game) {
    return 'Claim Deck ជាកម្មវិធីជំនួយឯករាជ្យ។ វាមិនមានទំនាក់ទំនង ឬត្រូវបានគាំទ្រដោយអ្នកបង្កើត $game ទេ។';
  }

  @override
  String get updateChecking => 'កំពុងពិនិត្យការអាប់ដេត…';

  @override
  String get updateNone => 'អ្នកកំពុងប្រើកំណែចុងក្រោយ។';

  @override
  String get updateAvailableTitle => 'មានការអាប់ដេត';

  @override
  String get updateAvailableBody =>
      'កំណែថ្មីរបស់ Claim Deck រួចរាល់ ជាមួយការកែលម្អ។';

  @override
  String get updateRequiredTitle => 'ត្រូវការអាប់ដេត';

  @override
  String get updateRequiredBody =>
      'កំណែនេះលែងគាំទ្រហើយ។ សូមអាប់ដេតដើម្បីបន្តទាមទាររង្វាន់។';

  @override
  String get adPrivacy => 'ជម្រើសឯកជនភាពផ្សាយពាណិជ្ជកម្ម';

  @override
  String get adPrivacySubtitle =>
      'ប្តូររបៀបដែលផ្សាយពាណិជ្ជកម្មប្រើទិន្នន័យរបស់អ្នក';

  @override
  String get adPrivacyFailed => 'មិនអាចបើកជម្រើសនេះបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get updateNow => 'អាប់ដេត';

  @override
  String get later => 'ពេលក្រោយ';

  @override
  String get updateCheckFailed =>
      'មិនអាចពិនិត្យការអាប់ដេតបានទេ។ សូមព្យាយាមម្តងទៀតពេលក្រោយ។';

  @override
  String get linkUnavailable => 'តំណនេះមិនទាន់មានទេ។';

  @override
  String get appSettingsTitle => 'ការកំណត់កម្មវិធី';

  @override
  String get appearance => 'រូបរាង';

  @override
  String get themeSystem => 'តាមប្រព័ន្ធ';

  @override
  String get themeLight => 'ភ្លឺ';

  @override
  String get themeDark => 'ងងឹត';

  @override
  String get notifications => 'ការជូនដំណឹង';

  @override
  String get dailyReminder => 'ការរំលឹកប្រចាំថ្ងៃ';

  @override
  String get dailyReminderSubtitle => 'ទទួលការរំលឹកនៅពេលដល់ម៉ោងទាមទារ';

  @override
  String get reminderTime => 'ម៉ោងរំលឹក';

  @override
  String get systemNotificationSettings => 'ការកំណត់ការជូនដំណឹងប្រព័ន្ធ';

  @override
  String get systemNotificationSettingsSubtitle =>
      'គ្រប់គ្រងការអនុញ្ញាតក្នុងការកំណត់ឧបករណ៍';

  @override
  String get notificationPermissionDenied =>
      'ការជូនដំណឹងត្រូវបានបិទ។ សូមបើកវានៅក្នុងការកំណត់ប្រព័ន្ធ។';

  @override
  String get reminderTitle => 'រង្វាន់ប្រចាំថ្ងៃរបស់អ្នកមកដល់ហើយ 🎁';

  @override
  String reminderBody(String game) {
    return 'អំណោយ $game ថ្មីកំពុងរង់ចាំ។ ទាមទារមុនពេលផុតកំណត់!';
  }

  @override
  String get language => 'ភាសា';

  @override
  String get languageSystem => 'តាមប្រព័ន្ធ';

  @override
  String get storage => 'ទំហំផ្ទុក';

  @override
  String get cacheSize => 'រូបភាព និងទិន្នន័យដែលបានរក្សាទុក';

  @override
  String get clearCache => 'សម្អាតឃ្លាំងសម្ងាត់';

  @override
  String get clearCacheConfirmTitle => 'សម្អាតឃ្លាំងសម្ងាត់?';

  @override
  String get clearCacheConfirmBody =>
      'រូបភាពដែលបានទាញយកនឹងត្រូវលុប។ វានឹងផ្ទុកឡើងវិញនៅពេលត្រូវការ។';

  @override
  String get cacheCleared => 'បានសម្អាតឃ្លាំងសម្ងាត់';

  @override
  String get resetPreferences => 'កំណត់ចំណូលចិត្តឡើងវិញ';

  @override
  String get resetPreferencesSubtitle => 'ស្តាររូបរាង ភាសា និងការរំលឹកលំនាំដើម';

  @override
  String get resetConfirmBody =>
      'វានឹងកំណត់រូបរាង ភាសា និងការរំលឹកឡើងវិញនៅលើឧបករណ៍នេះ។';

  @override
  String get reset => 'កំណត់ឡើងវិញ';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get clear => 'សម្អាត';

  @override
  String get open => 'បើក';
}
