import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/constants/app_config.dart';
import 'ad_units.dart';

/// Single gate for every ad in the app (Android only).
///
/// No ad is requested until Google's consent platform (UMP) allows it and the
/// API has supplied an enabled unit ID. Any failure simply means no ads.
class AdsService extends ChangeNotifier {
  AdsService({InterstitialPacer? pacer})
      : _pacer = pacer ?? InterstitialPacer();

  static bool get supported => Platform.isAndroid && AppConfig.adsEnabled;

  final InterstitialPacer _pacer;
  AdUnits _units = AdUnits.none;
  bool _canRequest = false;
  bool _privacyOptionsRequired = false;
  bool _consentStarted = false;
  Future<InitializationStatus>? _sdkInit;
  InterstitialAd? _interstitial;
  bool _loadingInterstitial = false;

  String? get bannerUnit => _canRequest ? _units.banner : null;
  String? get nativeUnit => _canRequest ? _units.native : null;
  String? get _interstitialUnit => _canRequest ? _units.interstitial : null;

  /// True when the user must be able to reopen the consent form (EEA/UK).
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  /// Applies the `settings` object returned by register-device.
  void configure(Object? settings) {
    if (!supported) return;
    final units = kReleaseMode ? AdUnits.fromSettings(settings) : AdUnits.test;
    if (units == _units) return;
    _units = units;
    _dropInterstitial();
    notifyListeners();
    _preloadInterstitial();
  }

  /// Runs the UMP flow. Call once the first screen is visible.
  Future<void> gatherConsent() async {
    if (!supported || _consentStarted) return;
    _consentStarted = true;
    try {
      // Consent from an earlier session stays valid while this one refreshes.
      await _refresh();
      final updated = Completer<bool>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => updated.complete(true),
        (error) {
          debugPrint('Ad consent update failed: ${error.message}');
          updated.complete(false);
        },
      );
      if (await updated.future) {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      }
      await _refresh();
    } catch (e) {
      if (kDebugMode) debugPrint('Ad consent failed: $e');
    }
  }

  Future<bool> showPrivacyOptions() async {
    try {
      FormError? failure;
      await ConsentForm.showPrivacyOptionsForm((e) => failure = e);
      await _refresh();
      return failure == null;
    } catch (_) {
      return false;
    }
  }

  Future<void> _refresh() async {
    final info = ConsentInformation.instance;
    final canRequest = await info.canRequestAds();
    final options = await info.getPrivacyOptionsRequirementStatus();
    if (canRequest) {
      await (_sdkInit ??= MobileAds.instance.initialize());
    } else {
      _dropInterstitial();
    }
    _canRequest = canRequest;
    _privacyOptionsRequired =
        options == PrivacyOptionsRequirementStatus.required;
    notifyListeners();
    _preloadInterstitial();
  }

  void recordClaim() => _pacer.recordClaim();

  /// Shows an interstitial at a natural break (leaving a reward), if one is due
  /// and already loaded. Never makes the user wait for an ad.
  void maybeShowInterstitial() {
    if (_interstitialUnit == null || !_pacer.isDue(DateTime.now())) return;
    final ad = _interstitial;
    if (ad == null) {
      _preloadInterstitial();
      return;
    }
    _interstitial = null;
    _pacer.recordShown(DateTime.now());
    void finish(InterstitialAd ad) {
      ad.dispose();
      _preloadInterstitial();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, _) => finish(ad),
    );
    ad.show();
  }

  void _preloadInterstitial() {
    final unit = _interstitialUnit;
    if (unit == null || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          // The unit may have been switched off while this was loading.
          if (unit == _interstitialUnit) {
            _interstitial = ad;
          } else {
            ad.dispose();
          }
        },
        onAdFailedToLoad: (_) => _loadingInterstitial = false,
      ),
    );
  }

  void _dropInterstitial() {
    _interstitial?.dispose();
    _interstitial = null;
  }
}
