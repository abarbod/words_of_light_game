/// Centralized constants — no magic numbers/strings outside this file.
abstract final class AppConstants {
  // Board
  static const int boardSize = 8;
  static const int piecesPerTray = 3;

  // Scoring (PRD §5.4)
  static const int pointsPerCellPlaced = 1;
  static const int pointsPerLineCleared = 80;

  // Combo multipliers (PRD §5.3) — index = total lines cleared in one move.
  static const Map<int, int> comboMultipliers = {
    1: 1,
    2: 2,
    3: 3,
    4: 4,
    5: 4,
    6: 4,
    7: 4,
    8: 4,
  };

  // Continue
  static const int maxContinuesPerGame = 1;
  static const int continueCellsCleared = 5;

  // Persistence keys
  static const String prefsHighScore = 'high_score';
  static const String prefsRemoveAds = 'remove_ads';
  static const String prefsGameOverCount = 'game_over_count';
  static const String prefsLanguage = 'language';
  static const String prefsSoundEnabled = 'sound_enabled';
  static const String prefsMusicEnabled = 'music_enabled';
  static const String prefsActiveTheme = 'active_theme';
  static const String prefsArabicNumerals = 'arabic_numerals';
  static const String prefsHijriCalendar = 'hijri_calendar';

  // Routes
  static const String routeSplash = '/splash';
  static const String routeHome = '/home';
  static const String routeGame = '/game';
  static const String routeLeaderboard = '/leaderboard';
  static const String routeThemes = '/themes';
  static const String routeSettings = '/settings';

  // Animation timing (PRD §6.4)
  static const Duration placeAnimation = Duration(milliseconds: 80);
  static const Duration clearAnimation = Duration(milliseconds: 300);
  static const Duration comboAnimation = Duration(milliseconds: 600);
  static const Duration gameOverDimAnimation = Duration(milliseconds: 400);
  static const Duration scoreCardRiseAnimation = Duration(milliseconds: 350);
  static const Duration uiTransition = Duration(milliseconds: 180);

  // Ads
  static const String testInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String testRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const int interstitialEveryNGameOvers = 2;

  // IAP product IDs
  static const String iapRemoveAds = 'remove_ads';
  static const String iapThemeOttoman = 'theme_ottoman';
  static const String iapThemeDesert = 'theme_desert';
  static const String iapThemeModern = 'theme_modern';
  static const String iapBundleAllThemes = 'bundle_all_themes';
  static const String iapRamadanPack = 'ramadan_pack';

  // Firestore collections
  static const String fsScores = 'scores';
  static const String fsDaily = 'daily';
}
