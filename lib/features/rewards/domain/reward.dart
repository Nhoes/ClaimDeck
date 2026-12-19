import 'package:equatable/equatable.dart';

/// A Match Masters reward post (`PostResource` in the claiminme API).
class Reward extends Equatable {
  const Reward({
    required this.id,
    required this.title,
    required this.link,
    required this.imageUrl,
    required this.rewardType,
    required this.amount,
    required this.releasedDate,
    required this.expiredDate,
    required this.isClaimed,
    required this.numViews,
    required this.numShares,
  });

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?)?.trim() ?? '',
      link: (json['link'] as String?)?.trim() ?? '',
      imageUrl: json['image_url'] as String?,
      rewardType: (json['reward_type'] as String?) ?? 'booster',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      releasedDate: _date(json['released_date']),
      expiredDate: _date(json['expired_date']),
      isClaimed: _bool(json['is_claimed']),
      numViews: (json['num_views'] as num?)?.toInt() ?? 0,
      numShares: (json['num_shares'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String title;
  final String link;
  final String? imageUrl;

  /// Raw type from the API, e.g. `booster`, `coins`, `spin`.
  final String rewardType;
  final int amount;
  final DateTime? releasedDate;
  final DateTime? expiredDate;
  final bool isClaimed;
  final int numViews;
  final int numShares;

  bool get isExpired =>
      expiredDate != null && expiredDate!.isBefore(DateTime.now());

  bool get isNew =>
      releasedDate != null &&
      DateTime.now().difference(releasedDate!) < const Duration(hours: 24);

  bool get isPopular => numViews >= 1000;

  bool get hasLink => Uri.tryParse(link)?.hasScheme ?? false;

  /// "Booster", "Coins"... for display.
  String get typeLabel {
    final cleaned = rewardType.replaceAll(RegExp('[_-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'Reward';
    return cleaned
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String get displayTitle => title.isNotEmpty
      ? title
      : amount > 0
          ? '$amount $typeLabel'
          : typeLabel;

  Reward copyWith({bool? isClaimed, int? numViews, int? numShares}) => Reward(
        id: id,
        title: title,
        link: link,
        imageUrl: imageUrl,
        rewardType: rewardType,
        amount: amount,
        releasedDate: releasedDate,
        expiredDate: expiredDate,
        isClaimed: isClaimed ?? this.isClaimed,
        numViews: numViews ?? this.numViews,
        numShares: numShares ?? this.numShares,
      );

  static DateTime? _date(Object? raw) => raw is String && raw.isNotEmpty
      ? DateTime.tryParse(raw)?.toLocal()
      : null;

  static bool _bool(Object? raw) {
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    if (raw is String) return raw == '1' || raw.toLowerCase() == 'true';
    return false;
  }

  @override
  List<Object?> get props => [
        id,
        title,
        link,
        imageUrl,
        rewardType,
        amount,
        releasedDate,
        expiredDate,
        isClaimed,
        numViews,
        numShares,
      ];
}

/// One page of a paginated list.
class RewardPage {
  const RewardPage({required this.items, required this.hasMore, this.total});
  final List<Reward> items;
  final bool hasMore;
  final int? total;
}
