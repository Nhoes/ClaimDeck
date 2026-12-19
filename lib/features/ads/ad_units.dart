import 'package:flutter/foundation.dart';

/// Android ad unit IDs for this game.
///
/// They come from `settings.ads.android` in the register-device response, which
/// is managed in the ClaimInMe admin (Game > Android). A format that is turned
/// off there, or has no unit ID, is null here and never requested.
@immutable
class AdUnits {
  const AdUnits({this.banner, this.interstitial, this.native});

  static const none = AdUnits();

  /// Google's public test units. Clicking live ads while developing can get the
  /// AdMob account suspended, so only release builds use the API's units.
  static const test = AdUnits(
    banner: 'ca-app-pub-3940256099942544/9214589741',
    interstitial: 'ca-app-pub-3940256099942544/1033173712',
    native: 'ca-app-pub-3940256099942544/2247696110',
  );

  final String? banner;
  final String? interstitial;
  final String? native;

  factory AdUnits.fromSettings(Object? settings) {
    final ads = settings is Map ? settings['ads'] : null;
    final android = ads is Map ? ads['android'] : null;
    if (android is! Map) return none;

    String? unit(String format) {
      final value = android[format];
      if (value is! Map || value['enabled'] != true) return null;
      final id = value['unit_id'];
      return id is String && id.trim().isNotEmpty ? id.trim() : null;
    }

    return AdUnits(
      banner: unit('banner'),
      interstitial: unit('interstitial'),
      native: unit('native'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AdUnits &&
      other.banner == banner &&
      other.interstitial == interstitial &&
      other.native == native;

  @override
  int get hashCode => Object.hash(banner, interstitial, native);
}

/// Decides when an interstitial may show: every [claimsPerAd] new claims, and
/// never within [minInterval] of the previous one.
class InterstitialPacer {
  InterstitialPacer({
    this.claimsPerAd = 3,
    this.minInterval = const Duration(seconds: 90),
  });

  final int claimsPerAd;
  final Duration minInterval;

  int _claims = 0;
  DateTime? _lastShown;

  void recordClaim() => _claims++;

  bool isDue(DateTime now) {
    final last = _lastShown;
    return _claims >= claimsPerAd &&
        (last == null || now.difference(last) >= minInterval);
  }

  void recordShown(DateTime now) {
    _claims = 0;
    _lastShown = now;
  }
}
