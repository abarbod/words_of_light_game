import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/providers/game_state_provider.dart';
import 'package:words_of_light_game/providers/high_score_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/arabic_numerals.dart';

class ScoreDisplay extends ConsumerWidget {
  const ScoreDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameStateProvider);
    final highScore = ref.watch(highScoreProvider).value ?? 0;
    final localeCode = Localizations.localeOf(context).languageCode;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ScoreColumn(
              label: localeCode == 'ar' ? 'النقاط' : 'Score',
              value: state.score,
              highlight: true,
              localeCode: localeCode,
            ),
            if (state.lastCombo > 1)
              _ComboBadge(combo: state.lastCombo, localeCode: localeCode),
            _ScoreColumn(
              label: localeCode == 'ar' ? 'الأعلى' : 'Best',
              value: highScore,
              highlight: false,
              localeCode: localeCode,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  const _ScoreColumn({
    required this.label,
    required this.value,
    required this.highlight,
    required this.localeCode,
  });
  final String label;
  final int value;
  final bool highlight;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: GoogleFonts.tajawal(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          localizedNumber(value, localeCode: localeCode),
          style: GoogleFonts.tajawal(
            color: highlight ? AppColors.scoreGold : AppColors.textPrimary,
            fontSize: highlight ? 36 : 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ComboBadge extends StatelessWidget {
  const _ComboBadge({required this.combo, required this.localeCode});
  final int combo;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent, width: 2),
      ),
      child: Text(
        '×${localizedNumber(combo, localeCode: localeCode)}',
        style: GoogleFonts.tajawal(
          color: AppColors.scoreGold,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
