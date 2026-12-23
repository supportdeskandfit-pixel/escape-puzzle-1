import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ads/ad_manager.dart';

class UnifiedBannerAd extends StatefulWidget {
  const UnifiedBannerAd({super.key});

  @override
  State<UnifiedBannerAd> createState() => _UnifiedBannerAdState();
}

class _UnifiedBannerAdState extends State<UnifiedBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final banner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdManager.bannerId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) => _discardBanner(ad),
      ),
    );
    _banner = banner;
    unawaited(banner.load().catchError((Object _) => _discardBanner(banner)));
  }

  void _discardBanner(Ad ad) {
    if (!identical(_banner, ad)) return;
    _banner = null;
    ad.dispose();
  }

  @override
  void dispose() {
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
