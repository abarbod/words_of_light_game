import 'package:shared_preferences/shared_preferences.dart';
import 'package:words_of_light_game/utils/app_constants.dart';
import 'package:words_of_light_game/utils/logger.dart';

/// AdMob integration stub.
///
/// To wire to real ads:
///   1. Add `google_mobile_ads: ^5.x` to pubspec.yaml
///   2. Configure App ID in `AndroidManifest.xml` and `Info.plist`
///   3. Replace the `_showInterstitial`/`_showRewarded` no-ops with
///      `InterstitialAd.load(...)` / `RewardedAd.load(...)` calls.
///   4. Switch from `testInterstitialId`/`testRewardedId` to real unit IDs
///      ONLY in production builds.
///
/// Until then this service is a tracker-only stub: it counts game-overs and
/// honors the remove-ads entitlement, so the rest of the app can call
/// `maybeShowInterstitial` / `showRewardedContinue` without conditional
/// imports.
class AdService {
  AdService();

  Future<void> init() async {
    // TODO(adservice): MobileAds.instance.initialize();
    logMessage(
      'AdService initialized (stub — no real ads loaded)',
      name: 'AdService',
    );
  }

  /// PRD §8.1 — interstitial after every 2nd game over, gated by remove_ads.
  /// Returns true if an ad would have been shown.
  Future<bool> maybeShowInterstitial() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppConstants.prefsRemoveAds) ?? false) return false;

    final count = (prefs.getInt(AppConstants.prefsGameOverCount) ?? 0) + 1;
    await prefs.setInt(AppConstants.prefsGameOverCount, count);
    if (count % AppConstants.interstitialEveryNGameOvers != 0) return false;

    return _showInterstitial();
  }

  /// Player-initiated rewarded ad for "continue". Returns true on completion.
  Future<bool> showRewardedContinue() async {
    return _showRewarded();
  }

  /// Player-initiated rewarded ad for "hint". Returns true on completion.
  Future<bool> showRewardedHint() async {
    return _showRewarded();
  }

  Future<bool> _showInterstitial() async {
    logMessage(
      'would show interstitial (test id ${AppConstants.testInterstitialId})',
      name: 'AdService',
    );
    return true;
  }

  Future<bool> _showRewarded() async {
    logMessage(
      'would show rewarded ad (test id ${AppConstants.testRewardedId})',
      name: 'AdService',
    );
    return true;
  }
}
