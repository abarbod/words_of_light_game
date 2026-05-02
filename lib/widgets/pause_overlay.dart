import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/providers/game_state.dart';
import 'package:words_of_light_game/providers/game_state_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';

class PauseOverlay extends ConsumerWidget {
  const PauseOverlay({required this.onExit, super.key});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameStateProvider);
    if (state.status is! GamePaused) return const SizedBox.shrink();

    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';

    return ColoredBox(
      color: AppColors.overlayDim,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isAr ? 'اللعبة متوقفة' : 'Paused',
              style: GoogleFonts.tajawal(
                color: AppColors.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => ref.read(gameStateProvider.notifier).resume(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonPrimary,
                foregroundColor: AppColors.buttonOnPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
              ),
              child: Text(
                isAr ? 'متابعة' : 'Resume',
                style: GoogleFonts.tajawal(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onExit,
              child: Text(
                isAr ? 'الرئيسية' : 'Home',
                style: GoogleFonts.tajawal(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
