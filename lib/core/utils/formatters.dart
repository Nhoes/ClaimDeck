import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get localeName => Localizations.localeOf(this).toString();
}

class Formatters {
  Formatters._();

  /// 1234 -> "1.2K".
  static String compact(int value, String locale) =>
      NumberFormat.compact(locale: locale).format(value);

  static String date(DateTime d, String locale) =>
      DateFormat.yMMMd(locale).add_jm().format(d);

  static String shortDate(DateTime d, String locale) =>
      DateFormat.MMMd(locale).format(d);

  /// "2d 4h left" / "3h 10m left" / "12m left", or null if already expired.
  static String? timeLeft(DateTime? expires, AppLocalizations l10n) {
    if (expires == null) return null;
    final left = expires.difference(DateTime.now());
    if (left.isNegative) return null;
    if (left.inDays >= 1) {
      return l10n.leftDaysHours(left.inDays, left.inHours % 24);
    }
    if (left.inHours >= 1) {
      return l10n.leftHoursMinutes(left.inHours, left.inMinutes % 60);
    }
    return l10n.leftMinutes(left.inMinutes < 1 ? 1 : left.inMinutes);
  }

  /// "Just now" / "5m ago" / "3h ago" / "Dec 3".
  static String ago(DateTime? d, AppLocalizations l10n, String locale) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return l10n.justNow;
    if (diff.inHours < 1) return l10n.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.hoursAgo(diff.inHours);
    return shortDate(d, locale);
  }
}
