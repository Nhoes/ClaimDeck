import 'package:claim_deck/features/rewards/domain/reward.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> json({Object? isClaimed = 0, String? expires}) => {
        'id': 7,
        'title': 'Free Booster',
        'link': 'https://matchmasters.onelink.me/abc',
        'image_url': null,
        'reward_type': 'booster',
        'amount': 3,
        'released_date':
            DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'expired_date': expires ??
            DateTime.now().add(const Duration(days: 2)).toIso8601String(),
        'is_claimed': isClaimed,
        'num_views': 1500,
        'num_shares': 12,
      };

  test('parses the PostResource payload', () {
    final r = Reward.fromJson(json());
    expect(r.id, 7);
    expect(r.typeLabel, 'Booster');
    expect(r.isClaimed, isFalse);
    expect(r.isExpired, isFalse);
    expect(r.isNew, isTrue);
    expect(r.isPopular, isTrue);
    expect(r.hasLink, isTrue);
  });

  test('is_claimed accepts 1, true and "1"', () {
    expect(Reward.fromJson(json(isClaimed: 1)).isClaimed, isTrue);
    expect(Reward.fromJson(json(isClaimed: true)).isClaimed, isTrue);
    expect(Reward.fromJson(json(isClaimed: '1')).isClaimed, isTrue);
  });

  test('detects expired rewards', () {
    final past =
        DateTime.now().subtract(const Duration(minutes: 1)).toIso8601String();
    expect(Reward.fromJson(json(expires: past)).isExpired, isTrue);
  });

  test('falls back to amount + type when the title is empty', () {
    final r = Reward.fromJson({...json(), 'title': ''});
    expect(r.displayTitle, '3 Booster');
  });
}
