import 'package:flutter/material.dart';
import 'package:words_of_light_game/utils/app_colors.dart';

/// PRD §6.1 — each theme is a full skin (palette + tile art + sound pack).
/// In v1 we only ship Zellige with code-rendered tiles; remaining themes
/// stub out the asset paths until art lands.
enum ThemeId {
  zellige,
  qufi,
  ottoman,
  ramadan,
  desert,
  modern,
}

@immutable
class ThemeModel {
  const ThemeModel({
    required this.id,
    required this.arabicName,
    required this.englishName,
    required this.background,
    required this.gridLine,
    required this.emptyCell,
    required this.filledBase,
    required this.accent,
    required this.tileImagePath,
    required this.ambientMusicPath,
    required this.unlockMethod,
  });

  final ThemeId id;
  final String arabicName;
  final String englishName;

  final Color background;
  final Color gridLine;
  final Color emptyCell;
  final Color filledBase;
  final Color accent;

  /// Asset path for filled-cell tile art. Empty string = render via color only.
  final String tileImagePath;

  /// Asset path for ambient music loop. Empty string = silent.
  final String ambientMusicPath;

  final ThemeUnlock unlockMethod;
}

sealed class ThemeUnlock {
  const ThemeUnlock();
}

final class FreeUnlock extends ThemeUnlock {
  const FreeUnlock();
}

final class ScoreUnlock extends ThemeUnlock {
  const ScoreUnlock(this.threshold);
  final int threshold;
}

final class IapUnlock extends ThemeUnlock {
  const IapUnlock(this.productId, this.priceLabel);
  final String productId;
  final String priceLabel;
}

final class SeasonalUnlock extends ThemeUnlock {
  const SeasonalUnlock();
}

abstract final class ThemeCatalog {
  static const ThemeModel zellige = ThemeModel(
    id: ThemeId.zellige,
    arabicName: 'زليج',
    englishName: 'Zellige',
    background: AppColors.background,
    gridLine: AppColors.gridLine,
    emptyCell: AppColors.emptyCell,
    filledBase: AppColors.filledBase,
    accent: AppColors.accent,
    tileImagePath: '',
    ambientMusicPath: '',
    unlockMethod: FreeUnlock(),
  );

  static const ThemeModel qufi = ThemeModel(
    id: ThemeId.qufi,
    arabicName: 'كوفي',
    englishName: 'Kufic',
    background: Color(0xFF1A1A2E),
    gridLine: Color(0xFF2D2D5A),
    emptyCell: Color(0xFF252548),
    filledBase: Color(0xFFE8DCC4),
    accent: Color(0xFFD4AF37),
    tileImagePath: '',
    ambientMusicPath: '',
    unlockMethod: ScoreUnlock(500),
  );

  static const ThemeModel ottoman = ThemeModel(
    id: ThemeId.ottoman,
    arabicName: 'عثماني',
    englishName: 'Ottoman',
    background: Color(0xFF3B1F2B),
    gridLine: Color(0xFF5A2E3F),
    emptyCell: Color(0xFF4A2535),
    filledBase: Color(0xFFC9A0DC),
    accent: Color(0xFFD4AF37),
    tileImagePath: '',
    ambientMusicPath: '',
    unlockMethod: IapUnlock('theme_ottoman', r'$0.99'),
  );

  static const ThemeModel ramadan = ThemeModel(
    id: ThemeId.ramadan,
    arabicName: 'رمضان',
    englishName: 'Ramadan',
    background: Color(0xFF2C1810),
    gridLine: Color(0xFF4A2F1F),
    emptyCell: Color(0xFF3B2418),
    filledBase: Color(0xFFFFB347),
    accent: Color(0xFFFFD700),
    tileImagePath: '',
    ambientMusicPath: '',
    unlockMethod: SeasonalUnlock(),
  );

  static const ThemeModel desert = ThemeModel(
    id: ThemeId.desert,
    arabicName: 'الصحراء',
    englishName: 'Desert',
    background: Color(0xFF8B4513),
    gridLine: Color(0xFFA0522D),
    emptyCell: Color(0xFF704030),
    filledBase: Color(0xFFF4A460),
    accent: Color(0xFFFFD700),
    tileImagePath: '',
    ambientMusicPath: '',
    unlockMethod: IapUnlock('theme_desert', r'$0.99'),
  );

  static const ThemeModel modern = ThemeModel(
    id: ThemeId.modern,
    arabicName: 'عصري',
    englishName: 'Modern',
    background: Color(0xFF1A4D4D),
    gridLine: Color(0xFF2D6A6A),
    emptyCell: Color(0xFF205959),
    filledBase: Color(0xFFE0F7F7),
    accent: Color(0xFF00BCD4),
    tileImagePath: '',
    ambientMusicPath: '',
    unlockMethod: IapUnlock('theme_modern', r'$0.99'),
  );

  static const List<ThemeModel> all = [
    zellige,
    qufi,
    ottoman,
    ramadan,
    desert,
    modern,
  ];

  static ThemeModel byId(ThemeId id) {
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => zellige,
    );
  }
}
