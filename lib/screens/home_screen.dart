import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/providers/high_score_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/app_constants.dart';
import 'package:words_of_light_game/utils/arabic_numerals.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';
    final highScore = ref.watch(highScoreProvider).value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Text(
                'كلمات النور',
                textAlign: TextAlign.center,
                style: GoogleFonts.tajawal(
                  color: AppColors.scoreGold,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isAr ? 'بلوك بلاست عربي' : 'Block Blast Arabic',
                textAlign: TextAlign.center,
                style: GoogleFonts.tajawal(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              if (highScore > 0)
                Text(
                  '${isAr ? 'الأعلى' : 'Best'}: '
                  '${localizedNumber(highScore, localeCode: localeCode)}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.tajawal(
                    color: AppColors.scoreGold,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const Spacer(),
              _HomeButton(
                label: isAr ? 'العب' : 'Play',
                primary: true,
                onPressed: () => context.go(AppConstants.routeGame),
              ),
              const SizedBox(height: 16),
              _HomeButton(
                label: isAr ? 'المتصدرون' : 'Leaderboard',
                onPressed: () => context.go(AppConstants.routeLeaderboard),
              ),
              const SizedBox(height: 16),
              _HomeButton(
                label: isAr ? 'السمات' : 'Themes',
                onPressed: () => context.go(AppConstants.routeThemes),
              ),
              const SizedBox(height: 16),
              _HomeButton(
                label: isAr ? 'الإعدادات' : 'Settings',
                onPressed: () => context.go(AppConstants.routeSettings),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  const _HomeButton({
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
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              primary ? AppColors.buttonPrimary : Colors.transparent,
          foregroundColor:
              primary ? AppColors.buttonOnPrimary : AppColors.textPrimary,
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
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
