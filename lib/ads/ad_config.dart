import 'package:flutter/foundation.dart';

class AdConfig {
  const AdConfig._();

  /// Uses official Google test IDs in debug/profile mode and production IDs in
  /// release builds (`kReleaseMode == true`).
  static const bool useTestIds = !kReleaseMode;

  // Official Google Mobile Ads iOS Test Ad Unit IDs
  static const String _testBannerIos =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _testInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _testRewardedIos =
      'ca-app-pub-3940256099942544/1712485313';

  // Official Google Mobile Ads Android Test Ad Unit IDs
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';

  // Production iOS Ad Unit IDs (kept separate from test IDs)
  static const String _prodBannerIos =
      'ca-app-pub-4592630080635142/4668849537';
  static const String _prodInterstitialIos =
      'ca-app-pub-4592630080635142/4338831996';
  static const String _prodRewardedIos =
      'ca-app-pub-4592630080635142/9399586986';
  static const String _prodBannerAndroid = 'REPLACE_WITH_PROD_BANNER_ANDROID';
  static const String _prodInterstitialAndroid =
      'REPLACE_WITH_PROD_INTERSTITIAL_ANDROID';
  static const String _prodRewardedAndroid =
      'REPLACE_WITH_PROD_REWARDED_ANDROID';

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  static String get bannerAdUnitId => useTestIds
      ? (_isAndroid ? _testBannerAndroid : _testBannerIos)
      : (_isAndroid ? _prodBannerAndroid : _prodBannerIos);

  static String get interstitialAdUnitId => useTestIds
      ? (_isAndroid ? _testInterstitialAndroid : _testInterstitialIos)
      : (_isAndroid ? _prodInterstitialAndroid : _prodInterstitialIos);

  static String get rewardedAdUnitId => useTestIds
      ? (_isAndroid ? _testRewardedAndroid : _testRewardedIos)
      : (_isAndroid ? _prodRewardedAndroid : _prodRewardedIos);
}
