import 'package:flutter/material.dart';

/// Palette for the default Zellige theme (PRD §6.2).
/// Theme-overridable values live in `ThemeModel` — these are fallbacks.
abstract final class AppColors {
  static const Color background = Color(0xFF0D3B38);
  static const Color gridLine = Color(0xFF1A5C57);
  static const Color emptyCell = Color(0xFF0F4440);
  static const Color filledBase = Color(0xFFC9A84C);
  static const Color clearFlash = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFFF5F0E8);
  static const Color textSecondary = Color(0xFFB8B0A0);
  static const Color accent = Color(0xFFE8B84B);
  static const Color scoreGold = Color(0xFFFFD700);

  static const Color overlayDim = Color(0x99000000);
  static const Color buttonPrimary = Color(0xFFC9A84C);
  static const Color buttonOnPrimary = Color(0xFF0D3B38);
}
