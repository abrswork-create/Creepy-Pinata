import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

class AdService {
  bool _initialized = false;
  RewardedAd? _rewardedAd;
  InterstitialAd? _interstitialAd;
  DateTime? _lastInterstitialShownAt;
  int _buttonClickCount = 0;

  static const Duration _interstitialCooldown = Duration(seconds: 20);
  static const int _clicksPerInterstitial = 2;

  bool get isRewardedReady => _rewardedAd != null;
  bool get isInterstitialReady => _interstitialAd != null;

  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((_) {});
    } catch (_) {}
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _requestAttIfNeeded();
      await _requestConsentIfNeeded();
      await MobileAds.instance.initialize().timeout(
        const Duration(milliseconds: 800),
        onTimeout: () => InitializationStatus({}),
      );
      _loadRewardedAd();
      _loadInterstitialAd();
    } catch (e) {
      debugPrint('AdService init skipped: $e');
    }
  }

  Future<void> _requestAttIfNeeded() async {
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } catch (_) {
      // Ignore on unsupported platforms / test environments.
    }
  }

  Future<void> _requestConsentIfNeeded() async {
    try {
      final params = ConsentRequestParameters();
      ConsentInformation.instance.requestConsentInfoUpdate(params, () async {
        if (await ConsentInformation.instance.isConsentFormAvailable()) {
          ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        }
      }, (_) {});
    } catch (_) {
      // Ignore in test/unsupported environments.
    }
  }

  void _loadRewardedAd() {
    try {
      RewardedAd.load(
        adUnitId: AdConfig.rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) => _rewardedAd = ad,
          onAdFailedToLoad: (_) => _rewardedAd = null,
        ),
      );
    } catch (_) {}
  }

  void _loadInterstitialAd() {
    try {
      InterstitialAd.load(
        adUnitId: AdConfig.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => _interstitialAd = ad,
          onAdFailedToLoad: (_) => _interstitialAd = null,
        ),
      );
    } catch (_) {}
  }

  /// Shows a rewarded ad and invokes [onUserEarnedReward] ONLY when the SDK
  /// confirms the user earned the reward.
  Future<bool> showRewardedAd({
    required VoidCallback onUserEarnedReward,
  }) async {
    final ad = _rewardedAd;
    if (ad == null) {
      _loadRewardedAd();
      return false;
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd();
      },
    );

    _rewardedAd = null;
    await ad.show(onUserEarnedReward: (_, _) => onUserEarnedReward());
    return true;
  }

  /// Frequency-capped interstitial for UI navigation/menu button clicks.
  /// Shows once every [_clicksPerInterstitial] clicks (with a [_interstitialCooldown]
  /// guard) so it appears occasionally without interrupting every click.
  Future<void> maybeShowButtonInterstitial() async {
    _buttonClickCount++;
    if (_buttonClickCount < _clicksPerInterstitial) {
      if (_interstitialAd == null) _loadInterstitialAd();
      return;
    }

    final now = DateTime.now();
    if (_lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!) < _interstitialCooldown) {
      return;
    }

    final shown = await maybeShowTransitionInterstitial(bypassCooldown: true);
    if (shown) {
      _buttonClickCount = 0;
    }
  }

  /// Shows an interstitial only at natural transitions with conservative
  /// cooldown limits. Never called on launch, exit, tap, or regular upgrades.
  Future<bool> maybeShowTransitionInterstitial({
    bool bypassCooldown = false,
  }) async {
    final now = DateTime.now();
    if (!bypassCooldown &&
        _lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!) < _interstitialCooldown) {
      return false;
    }
    final ad = _interstitialAd;
    if (ad == null) {
      _loadInterstitialAd();
      return false;
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitialAd();
      },
    );

    _interstitialAd = null;
    _lastInterstitialShownAt = now;
    await ad.show();
    return true;
  }

  BannerAd? createMenuBannerAd({required VoidCallback onLoaded}) {
    try {
      return BannerAd(
        adUnitId: AdConfig.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) => onLoaded(),
          onAdFailedToLoad: (ad, _) => ad.dispose(),
        ),
      )..load();
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _rewardedAd?.dispose();
    _interstitialAd?.dispose();
  }
}

final adServiceProvider = Provider<AdService>((ref) {
  final service = AdService();
  ref.onDispose(service.dispose);
  return service;
});
