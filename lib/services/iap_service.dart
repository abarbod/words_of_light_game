import 'package:shared_preferences/shared_preferences.dart';
import 'package:words_of_light_game/utils/app_constants.dart';
import 'package:words_of_light_game/utils/logger.dart';

/// In-App Purchase integration stub.
///
/// To wire real IAP:
///   1. Add `in_app_purchase: ^3.x` to pubspec.yaml
///   2. Register product IDs in App Store Connect + Google Play Console:
///      - `remove_ads`, `theme_ottoman`, `theme_desert`, `theme_modern`,
///        `bundle_all_themes`, `ramadan_pack`
///   3. Replace `_purchase` with `InAppPurchase.instance.buyNonConsumable(...)`
///   4. Verify receipts server-side before granting entitlement (PRD §8.2).
///
/// Apple App Store requires `restorePurchases` to ship — leave the
/// public method even when stubbed.
class IapService {
  IapService();

  static const Set<String> productIds = {
    AppConstants.iapRemoveAds,
    AppConstants.iapThemeOttoman,
    AppConstants.iapThemeDesert,
    AppConstants.iapThemeModern,
    AppConstants.iapBundleAllThemes,
    AppConstants.iapRamadanPack,
  };

  Future<bool> hasRemovedAds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.prefsRemoveAds) ?? false;
  }

  Future<bool> isUnlocked(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('iap_$productId') ?? false;
  }

  Future<bool> purchase(String productId) async {
    return _purchase(productId);
  }

  Future<void> restorePurchases() async {
    logMessage('restorePurchases (stub)', name: 'IapService');
    // TODO(iap): InAppPurchase.instance.restorePurchases();
  }

  Future<bool> _purchase(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    if (productId == AppConstants.iapRemoveAds) {
      await prefs.setBool(AppConstants.prefsRemoveAds, true);
    }
    await prefs.setBool('iap_$productId', true);
    logMessage(
      'simulated purchase complete: $productId',
      name: 'IapService',
    );
    return true;
  }
}
