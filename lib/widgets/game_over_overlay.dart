import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/providers/game_state.dart';
import 'package:words_of_light_game/providers/game_state_provider.dart';
import 'package:words_of_light_game/providers/high_score_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/arabic_numerals.dart';

class GameOverOverlay extends ConsumerWidget {
  const GameOverOverlay({required this.onExit, super.key});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameStateProvider);
    final status = state.status;
    if (status is! GameOver) return const SizedBox.shrink();

    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';

    final highScore = ref.watch(highScoreProvider).value ?? 0;
    final isNewHigh = status.finalScore > highScore;

    return ColoredBox(
      color: AppColors.overlayDim,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isAr ? 'انتهت اللعبة' : 'Game Over',
                style: GoogleFonts.tajawal(
                  color: AppColors.textPrimary,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              if (isNewHigh)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    isAr ? '! رقم قياسي جديد' : 'New high score!',
                    style: GoogleFonts.tajawal(
                      color: AppColors.scoreGold,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Text(
                localizedNumber(status.finalScore, localeCode: localeCode),
                style: GoogleFonts.tajawal(
                  color: AppColors.scoreGold,
                  fontSize: 64,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 32),
              if (status.canContinue)
                _OverlayButton(
                  label: isAr ? 'واصل (شاهد إعلان)' : 'Continue (watch ad)',
                  onPressed: () =>
                      ref.read(gameStateProvider.notifier).continueGame(),
                  primary: true,
                ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: isAr ? 'لعبة جديدة' : 'New Game',
                onPressed: () => ref.read(gameStateProvider.notifier).newGame(),
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: isAr ? 'الرئيسية' : 'Home',
                onPressed: onExit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({
    required this.label,
    required this.onPressed,
    this.primary = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              primary ? AppColors.buttonPrimary : Colors.transparent,
          foregroundColor:
              primary ? AppColors.buttonOnPrimary : AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: primary ? AppColors.buttonPrimary : AppColors.accent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.tajawal(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
