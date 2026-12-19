import 'package:claim_deck/core/services/storage_service.dart';
import 'package:claim_deck/core/utils/formatters.dart';
import 'package:claim_deck/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('timeLeft picks the right unit', () {
    final now = DateTime.now();
    expect(
        Formatters.timeLeft(
            now.add(const Duration(days: 2, hours: 3, minutes: 1)), l10n),
        '2d 3h left');
    expect(
        Formatters.timeLeft(
            now.add(const Duration(hours: 5, minutes: 10, seconds: 5)), l10n),
        '5h 10m left');
    expect(Formatters.timeLeft(now.subtract(const Duration(minutes: 1)), l10n),
        isNull);
  });

  test('storage sizes are human readable', () {
    expect(StorageService.format(512), '512 B');
    expect(StorageService.format(1536), '1.5 KB');
    expect(StorageService.format(25 * 1024 * 1024), '25 MB');
  });
}
