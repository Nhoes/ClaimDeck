import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../injection_container.dart';
import 'ads_service.dart';

/// Banner above the navigation bar. Takes no space until an ad has loaded.
class BannerAdSlot extends StatelessWidget {
  const BannerAdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final ads = sl<AdsService>();
    return ListenableBuilder(
      listenable: ads,
      builder: (context, _) {
        final unit = ads.bannerUnit;
        if (unit == null) return const SizedBox.shrink();
        return _AdBox(
          key: ValueKey(unit),
          // Standard 320x50. The SDK's "large" adaptive size takes up to 15% of
          // the screen and pushes the rewards out of view on small phones.
          create: (listener) async => BannerAd(
            adUnitId: unit,
            size: AdSize.banner,
            request: const AdRequest(),
            listener: BannerAdListener(
              onAdLoaded: listener.loaded,
              onAdFailedToLoad: listener.failed,
            ),
          ),
          // The gap keeps the ad clear of the navigation bar's tap targets.
          builder: (ad) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              heightFactor: 1,
              child: SizedBox(
                width: (ad as BannerAd).size.width.toDouble(),
                height: ad.size.height.toDouble(),
                child: AdWidget(ad: ad),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Native ad card in the app's own colors. Takes no space until loaded.
class NativeAdSlot extends StatelessWidget {
  const NativeAdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final ads = sl<AdsService>();
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: ads,
      builder: (context, _) {
        final unit = ads.nativeUnit;
        if (unit == null) return const SizedBox.shrink();
        return _AdBox(
          key: ValueKey('$unit-${scheme.brightness}'),
          create: (listener) async => NativeAd(
            adUnitId: unit,
            request: const AdRequest(),
            nativeTemplateStyle: NativeTemplateStyle(
              templateType: TemplateType.medium,
              mainBackgroundColor: scheme.surfaceContainerLow,
              cornerRadius: 16,
              callToActionTextStyle: NativeTemplateTextStyle(
                textColor: scheme.onPrimary,
                backgroundColor: scheme.primary,
              ),
              primaryTextStyle:
                  NativeTemplateTextStyle(textColor: scheme.onSurface),
              secondaryTextStyle:
                  NativeTemplateTextStyle(textColor: scheme.onSurfaceVariant),
              tertiaryTextStyle:
                  NativeTemplateTextStyle(textColor: scheme.onSurfaceVariant),
            ),
            listener: NativeAdListener(
              onAdLoaded: listener.loaded,
              onAdFailedToLoad: listener.failed,
            ),
          ),
          builder: (ad) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SizedBox(height: 340, child: AdWidget(ad: ad as NativeAd)),
          ),
        );
      },
    );
  }
}

class _AdLoadListener {
  const _AdLoadListener(this.loaded, this.failed);
  final void Function(Ad ad) loaded;
  final void Function(Ad ad, LoadAdError error) failed;
}

/// Owns one ad: loads it, shows it once ready, and disposes it exactly once.
class _AdBox extends StatefulWidget {
  const _AdBox({super.key, required this.create, required this.builder});

  final Future<AdWithView?> Function(_AdLoadListener listener) create;
  final Widget Function(AdWithView ad) builder;

  @override
  State<_AdBox> createState() => _AdBoxState();
}

class _AdBoxState extends State<_AdBox> {
  AdWithView? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ad = await widget.create(_AdLoadListener(
      (_) {
        if (mounted) setState(() => _loaded = true);
      },
      (ad, error) {
        debugPrint('Ad failed to load: ${error.code} ${error.message}');
        if (_ad == null) return;
        _ad = null;
        ad.dispose();
        if (mounted) setState(() => _loaded = false);
      },
    ));
    if (ad == null) return;
    if (!mounted) {
      await ad.dispose();
      return;
    }
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    _ad = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    return _loaded && ad != null ? widget.builder(ad) : const SizedBox.shrink();
  }
}
