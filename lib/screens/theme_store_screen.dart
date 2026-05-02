import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';
import 'package:words_of_light_game/game/themes/theme_provider.dart';
import 'package:words_of_light_game/providers/settings_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

class ThemeStoreScreen extends ConsumerWidget {
  const ThemeStoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';
    final activeTheme = ref.watch(activeThemeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          isAr ? 'السمات' : 'Themes',
          style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppConstants.routeHome),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ThemeCatalog.all.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final theme = ThemeCatalog.all[index];
          final isActive = activeTheme.id == theme.id;
          return _ThemeCard(
            theme: theme,
            isActive: isActive,
            isAr: isAr,
            onSelect: () async {
              ref.read(activeThemeProvider.notifier).select(theme.id);
              await ref
                  .read(settingsProvider.notifier)
                  .setActiveTheme(theme.id);
            },
          );
        },
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.isActive,
    required this.isAr,
    required this.onSelect,
  });
  final ThemeModel theme;
  final bool isActive;
  final bool isAr;
  final VoidCallback onSelect;

  String _unlockLabel() {
    return switch (theme.unlockMethod) {
      FreeUnlock() => isAr ? 'مجاني' : 'Free',
      ScoreUnlock(:final threshold) =>
        isAr ? '$threshold نقطة' : '$threshold pts',
      IapUnlock(:final priceLabel) => priceLabel,
      SeasonalUnlock() => isAr ? 'موسمي' : 'Seasonal',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.scoreGold : theme.gridLine,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: theme.filledBase,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.accent),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? theme.arabicName : theme.englishName,
                  style: GoogleFonts.tajawal(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _unlockLabel(),
                  style: GoogleFonts.tajawal(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            const Icon(Icons.check_circle, color: AppColors.scoreGold)
          else
            ElevatedButton(
              onPressed: onSelect,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonPrimary,
                foregroundColor: AppColors.buttonOnPrimary,
              ),
              child: Text(
                isAr ? 'تطبيق' : 'Apply',
                style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}
