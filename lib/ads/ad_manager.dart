import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager extends ChangeNotifier {
  static const diagnosticsEnabled = kDebugMode || bool.fromEnvironment('ADMOB_DIAGNOSTICS');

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
  final _diagnostics = <String, String>{
    'Consent': 'Waiting for app startup.',
    'SDK': 'Waiting for consent.',
    'Banner': 'Open the menu or a level to request a banner.',
    'Interstitial': 'Waiting for SDK initialization.',
    'Google test banner': 'Open Ad Diagnostics to request a sample.',
  };
  Map<String, String> get diagnostics => Map.unmodifiable(_diagnostics);

  void recordDiagnostic(String item, String value) {
    if (!diagnosticsEnabled || _diagnostics[item] == value || _disposed) return;
    _diagnostics[item] = value;
    // Banner widgets can start loading during the same frame as their parent.
    scheduleMicrotask(() {
      if (!_disposed) notifyListeners();
    });
  }

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  bool get canShowAds => _initialized && _canRequest;
  bool get rewardedAdsEnabled => canShowAds && _rewardedId.isNotEmpty;
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  void initialize() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android ||
        !_configured || bannerId.isEmpty || _interstitialId.isEmpty) {
      recordDiagnostic('SDK', 'AdMob configuration is missing or unsupported.');
      return;
    }
    recordDiagnostic('Consent', 'Requesting consent status.');
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired(_refreshAfterForm),
      _refreshAfterForm,
    );
  }

  void showPrivacyOptions() {
    ConsentForm.showPrivacyOptionsForm(_refreshAfterForm);
  }

  void _refreshAfterForm(FormError? error) {
    unawaited(_refreshConsent(error));
  }

  Future<void> _refreshConsent(FormError? formError) async {
    final information = ConsentInformation.instance;
    try {
      _privacyOptionsRequired = await information.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      // A failure to read privacy options must not replace the consent check.
    }
    try {
      _canRequest = await information.canRequestAds();
      final status = _canRequest ? 'Ad requests allowed.' : 'Ad requests blocked by consent status.';
      recordDiagnostic('Consent', formError == null
          ? status
          : '$status UMP ${formError.errorCode}: ${formError.message}');
      if (_canRequest && !_initialized) {
        recordDiagnostic('SDK', 'Initializing Google Mobile Ads.');
        await MobileAds.instance.initialize();
        _initialized = true;
        recordDiagnostic('SDK', 'Google Mobile Ads initialized.');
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
    } catch (error) {
      recordDiagnostic('SDK', 'Ad setup failed: $error');
    }
  }

  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;

  void _preloadInterstitial() {
    if (_disposed || !canShowAds || _interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    recordDiagnostic('Interstitial', 'Requesting your ad unit.');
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
            recordDiagnostic('Interstitial', 'Loaded and ready.');
          }
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          recordDiagnostic('Interstitial', 'Code ${error.code}: ${error.message}');
        },
      ),
    ).catchError((Object error) {
      _loadingInterstitial = false;
      recordDiagnostic('Interstitial', 'Request failed: $error');
    }));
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
