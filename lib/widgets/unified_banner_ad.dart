import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../ads/ad_manager.dart';

class UnifiedBannerAd extends StatefulWidget {
  const UnifiedBannerAd({super.key, this.useGoogleSample = false});

  final bool useGoogleSample;

  @override
  State<UnifiedBannerAd> createState() => _UnifiedBannerAdState();
}

class _UnifiedBannerAdState extends State<UnifiedBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;
  Timer? _retry;
  bool _retryUsed = false;
  late final AdManager _ads;

  String get _placement => widget.useGoogleSample ? 'Google test banner' : 'Banner';

  @override
  void initState() {
    super.initState();
    _ads = context.read<AdManager>();
    _load();
  }

  void _load() {
    const samplePublisher = '3940256099942544';
    _ads.recordDiagnostic(_placement, 'Requesting an ad.');

    final banner = BannerAd(
      size: AdSize.banner,
      adUnitId: widget.useGoogleSample
          ? 'ca-app-pub-${samplePublisher}/6300978111'
          : AdManager.bannerId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) {
            _ads.recordDiagnostic(_placement, 'Loaded successfully.');
            setState(() => _loaded = true);
          }
        },
        onAdFailedToLoad: (ad, error) {
          _discardBanner(ad);
          _ads.recordDiagnostic(_placement, 'Code ${error.code}: ${error.message}');
          if (mounted && !_retryUsed && (error.code == 2 || error.code == 3)) {
            _retryUsed = true;
            _retry = Timer(const Duration(seconds: 35), () {
              if (mounted && _ads.canShowAds) _load();
            });
          }
        },
      ),
    );
    _banner = banner;
    unawaited(banner.load().catchError((Object error) {
      _discardBanner(banner);
      _ads.recordDiagnostic(_placement, 'Request failed: $error');
    }));
  }

  void _discardBanner(Ad ad) {
    if (!identical(_banner, ad)) return;
    _banner = null;
    ad.dispose();
  }

  @override
  void dispose() {
    _retry?.cancel();
    final banner = _banner;
    _banner = null;
    banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (!_loaded || banner == null) return const SizedBox.shrink();
    return SizedBox(
      width: banner.size.width.toDouble(),
      height: banner.size.height.toDouble(),
      child: AdWidget(ad: banner),
    );
  }
}
