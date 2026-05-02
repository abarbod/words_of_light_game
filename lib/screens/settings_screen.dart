import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:words_of_light_game/providers/settings_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = Localizations.localeOf(context).languageCode;
    final isAr = localeCode == 'ar';
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          isAr ? 'الإعدادات' : 'Settings',
          style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppConstants.routeHome),
        ),
      ),
      body: settingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(
          child: Text(
            'Error: $e',
            style: GoogleFonts.tajawal(color: AppColors.textPrimary),
          ),
        ),
        data: (settings) {
          final notifier = ref.read(settingsProvider.notifier);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _LanguageTile(
                isAr: isAr,
                current: settings.languageCode,
                onChanged: notifier.setLanguage,
              ),
              _SwitchTile(
                label: isAr ? 'الصوت' : 'Sound',
                value: settings.soundEnabled,
                onChanged: (v) => notifier.setSound(enabled: v),
              ),
              _SwitchTile(
                label: isAr ? 'الموسيقى' : 'Music',
                value: settings.musicEnabled,
                onChanged: (v) => notifier.setMusic(enabled: v),
              ),
              _SwitchTile(
                label: isAr ? 'أرقام عربية' : 'Arabic-Indic Numerals',
                value: settings.useArabicNumerals,
                onChanged: (v) => notifier.setArabicNumerals(enabled: v),
              ),
              _SwitchTile(
                label: isAr ? 'تقويم هجري' : 'Hijri Calendar',
                value: settings.useHijriCalendar,
                onChanged: (v) => notifier.setHijriCalendar(enabled: v),
              ),
              const SizedBox(height: 24),
              if (!settings.adsRemoved)
                _RemoveAdsButton(
                  isAr: isAr,
                  onPressed: notifier.markAdsRemoved,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.isAr,
    required this.current,
    required this.onChanged,
  });
  final bool isAr;
  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        isAr ? 'اللغة' : 'Language',
        style: GoogleFonts.tajawal(
          color: AppColors.textPrimary,
          fontSize: 18,
        ),
      ),
      trailing: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'ar', label: Text('العربية')),
          ButtonSegment(value: 'en', label: Text('English')),
        ],
        selected: {current},
        onSelectionChanged: (set) => onChanged(set.first),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(
        label,
        style: GoogleFonts.tajawal(
          color: AppColors.textPrimary,
          fontSize: 18,
        ),
      ),
      value: value,
      activeThumbColor: AppColors.scoreGold,
      onChanged: onChanged,
    );
  }
}

class _RemoveAdsButton extends StatelessWidget {
  const _RemoveAdsButton({required this.isAr, required this.onPressed});
  final bool isAr;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.buttonPrimary,
        foregroundColor: AppColors.buttonOnPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(
        isAr ? 'إزالة الإعلانات' : 'Remove Ads',
        style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}
