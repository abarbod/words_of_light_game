import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/providers/high_score_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/app_constants.dart';
import 'package:words_of_light_game/utils/arabic_numerals.dart';

/// Local-only leaderboard for v1 — Firestore-backed global tab is wired
/// in `LeaderboardService` once Firebase is configured.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';
    final highScore = ref.watch(highScoreProvider).value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          isAr ? 'المتصدرون' : 'Leaderboard',
          style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppConstants.routeHome),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isAr ? 'الرقم القياسي المحلي' : 'Local High Score',
              style: GoogleFonts.tajawal(
                color: AppColors.textSecondary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              localizedNumber(highScore, localeCode: localeCode),
              style: GoogleFonts.tajawal(
                color: AppColors.scoreGold,
                fontSize: 64,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              isAr
                  ? 'سيتم عرض المتصدرين العالميين قريباً.'
                  : 'Global leaderboard coming soon.',
              style: GoogleFonts.tajawal(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
