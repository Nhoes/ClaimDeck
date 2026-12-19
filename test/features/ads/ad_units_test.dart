import 'package:claim_deck/features/ads/ad_units.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> settings(Map<String, dynamic> android) => {
        'ads': {'android': android, 'ios': <String, dynamic>{}}
      };

  group('AdUnits.fromSettings', () {
    test('keeps only enabled formats that have a unit ID', () {
      final units = AdUnits.fromSettings(settings({
        'banner': {'enabled': true, 'unit_id': 'ca-app-pub-1/1'},
        'interstitial': {'enabled': false, 'unit_id': 'ca-app-pub-1/2'},
        'native': {'enabled': true, 'unit_id': null},
      }));
      expect(units, const AdUnits(banner: 'ca-app-pub-1/1'));
    });

    test('malformed or missing settings mean no ads', () {
      for (final value in [
        null,
        <String, dynamic>{},
        'x',
        {'ads': []}
      ]) {
        expect(AdUnits.fromSettings(value), AdUnits.none);
      }
    });
  });

  test('InterstitialPacer needs enough claims and time between ads', () {
    final pacer = InterstitialPacer();
    final t0 = DateTime(2026);
    expect(pacer.isDue(t0), isFalse);
    for (var i = 0; i < 3; i++) {
      pacer.recordClaim();
    }
    expect(pacer.isDue(t0), isTrue);

    pacer.recordShown(t0);
    expect(pacer.isDue(t0.add(const Duration(hours: 1))), isFalse);
    for (var i = 0; i < 3; i++) {
      pacer.recordClaim();
    }
    expect(pacer.isDue(t0.add(const Duration(seconds: 89))), isFalse);
    expect(pacer.isDue(t0.add(const Duration(seconds: 90))), isTrue);
  });
}
