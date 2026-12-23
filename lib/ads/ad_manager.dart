import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager extends ChangeNotifier {
  static const _configured = bool.fromEnvironment('ADMOB_ENABLED');
  static const bannerId = String.fromEnvironment('ADMOB_BANNER_ID');
  static const _interstitialId = String.fromEnvironment('ADMOB_INTERSTITIAL_ID');
  static const _rewardedId = String.fromEnvironment('ADMOB_REWARDED_ID');

  bool _initialized = false;
  bool _canRequest = false;
  bool _privacyOptionsRequired = false;
  bool _disposed = false;
  bool _showingFullScreenAd = false;
  int _completedLevels = 0;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  bool get canShowAds => _initialized && _canRequest;
  bool get rewardedAdsEnabled => canShowAds && _rewardedId.isNotEmpty;
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  void initialize() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android ||
        !_configured || bannerId.isEmpty || _interstitialId.isEmpty) {
      return;
    }
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) {
        unawaited(_refreshConsent());
      }),
      (_) => unawaited(_refreshConsent()),
    );
  }

  void showPrivacyOptions() {
    ConsentForm.showPrivacyOptionsForm((_) => unawaited(_refreshConsent()));
  }

  Future<void> _refreshConsent() async {
    try {
      final information = ConsentInformation.instance;
      _privacyOptionsRequired = await information.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      _canRequest = await information.canRequestAds();
      if (_canRequest && !_initialized) {
        await MobileAds.instance.initialize();
        _initialized = true;
      }
      if (_disposed) return;
      if (!canShowAds) {
        _interstitial?.dispose();
        _rewarded?.dispose();
        _interstitial = null;
        _rewarded = null;
      } else {
        _preloadInterstitial();
        _preloadRewarded();
      }
      notifyListeners();
    } catch (_) {
      // Ads are optional if initialization or consent cannot be resolved.
    }
  }

  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;

  void _preloadInterstitial() {
    if (_disposed || !canShowAds || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    unawaited(InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          if (_disposed || !canShowAds) {
            ad.dispose();
          } else {
            _interstitial = ad;
          }
        },
        onAdFailedToLoad: (_) => _loadingInterstitial = false,
      ),
    ).catchError((Object _) { _loadingInterstitial = false; }));
  }

  void _preloadRewarded() {
    if (_disposed || !rewardedAdsEnabled || _rewarded != null || _loadingRewarded) return;
    _loadingRewarded = true;
    unawaited(RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          if (_disposed || !canShowAds) {
            ad.dispose();
          } else {
            _rewarded = ad;
          }
        },
        onAdFailedToLoad: (_) => _loadingRewarded = false,
      ),
    ).catchError((Object _) { _loadingRewarded = false; }));
  }

  Future<void> onLevelComplete({required bool isSpecialLevel}) async {
    if (!canShowAds || isSpecialLevel) return;
    _completedLevels++;
    if (_completedLevels >= 4) await showInterstitial();
  }

  Future<void> showInterstitial() async {
    if (!canShowAds || _showingFullScreenAd) return;
    final ad = _interstitial;
    if (ad == null) {
      _preloadInterstitial();
      return;
    }
    _interstitial = null;
    _showingFullScreenAd = true;
    final closed = Completer<void>();
    void close() {
      if (closed.isCompleted) return;
      _showingFullScreenAd = false;
      ad.dispose();
      closed.complete();
      _preloadInterstitial();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _completedLevels = 0,
      onAdDismissedFullScreenContent: (_) => close(),
      onAdFailedToShowFullScreenContent: (_, __) => close(),
    );
    try {
      await ad.show();
    } catch (_) {
      close();
    }
    await closed.future;
  }

  /// Returns false when the player closes a working ad before earning its reward.
  /// When an ad cannot be shown, the game grants the existing free fallback.
  Future<bool> claimReward() async {
    if (!rewardedAdsEnabled) return true;
    if (_showingFullScreenAd) return false;
    final ad = _rewarded;
    if (ad == null) {
      _preloadRewarded();
      return true;
    }
    _rewarded = null;
    _showingFullScreenAd = true;
    var earned = false;
    final closed = Completer<bool>();
    void close(bool grantReward) {
      if (closed.isCompleted) return;
      _showingFullScreenAd = false;
      ad.dispose();
      closed.complete(grantReward);
      _preloadRewarded();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => close(earned),
      onAdFailedToShowFullScreenContent: (_, __) => close(true),
    );
    try {
      await ad.show(onUserEarnedReward: (_, __) => earned = true);
    } catch (_) {
      close(true);
    }
    return closed.future;
  }

  @override
  void dispose() {
    _disposed = true;
    _interstitial?.dispose();
    _rewarded?.dispose();
    super.dispose();
  }
}
