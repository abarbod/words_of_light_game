import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

part 'settings_provider.g.dart';

@immutable
class AppSettings {
  const AppSettings({
    required this.languageCode,
    required this.soundEnabled,
    required this.musicEnabled,
    required this.useArabicNumerals,
    required this.useHijriCalendar,
    required this.activeThemeId,
    required this.adsRemoved,
  });

  final String languageCode;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool useArabicNumerals;
  final bool useHijriCalendar;
  final ThemeId activeThemeId;
  final bool adsRemoved;

  static const AppSettings defaults = AppSettings(
    languageCode: 'ar',
    soundEnabled: true,
    musicEnabled: true,
    useArabicNumerals: true,
    useHijriCalendar: false,
    activeThemeId: ThemeId.zellige,
    adsRemoved: false,
  );

  AppSettings copyWith({
    String? languageCode,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? useArabicNumerals,
    bool? useHijriCalendar,
    ThemeId? activeThemeId,
    bool? adsRemoved,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      useArabicNumerals: useArabicNumerals ?? this.useArabicNumerals,
      useHijriCalendar: useHijriCalendar ?? this.useHijriCalendar,
      activeThemeId: activeThemeId ?? this.activeThemeId,
      adsRemoved: adsRemoved ?? this.adsRemoved,
    );
  }
}

@Riverpod(keepAlive: true)
class SettingsNotifier extends _$SettingsNotifier {
  SharedPreferences? _prefs;

  @override
  Future<AppSettings> build() async {
    _prefs = await SharedPreferences.getInstance();
    return _load();
  }

  AppSettings _load() {
    final p = _prefs!;
    final themeName = p.getString(AppConstants.prefsActiveTheme);
    final themeId = ThemeId.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => ThemeId.zellige,
    );
    return AppSettings(
      languageCode: p.getString(AppConstants.prefsLanguage) ?? 'ar',
      soundEnabled: p.getBool(AppConstants.prefsSoundEnabled) ?? true,
      musicEnabled: p.getBool(AppConstants.prefsMusicEnabled) ?? true,
      useArabicNumerals: p.getBool(AppConstants.prefsArabicNumerals) ?? true,
      useHijriCalendar: p.getBool(AppConstants.prefsHijriCalendar) ?? false,
      activeThemeId: themeId,
      adsRemoved: p.getBool(AppConstants.prefsRemoveAds) ?? false,
    );
  }

  Future<void> setLanguage(String code) async {
    await _prefs?.setString(AppConstants.prefsLanguage, code);
    state = AsyncData(state.requireValue.copyWith(languageCode: code));
  }

  Future<void> setSound({required bool enabled}) async {
    await _prefs?.setBool(AppConstants.prefsSoundEnabled, enabled);
    state = AsyncData(state.requireValue.copyWith(soundEnabled: enabled));
  }

  Future<void> setMusic({required bool enabled}) async {
    await _prefs?.setBool(AppConstants.prefsMusicEnabled, enabled);
    state = AsyncData(state.requireValue.copyWith(musicEnabled: enabled));
  }

  Future<void> setArabicNumerals({required bool enabled}) async {
    await _prefs?.setBool(AppConstants.prefsArabicNumerals, enabled);
    state = AsyncData(state.requireValue.copyWith(useArabicNumerals: enabled));
  }

  Future<void> setHijriCalendar({required bool enabled}) async {
    await _prefs?.setBool(AppConstants.prefsHijriCalendar, enabled);
    state = AsyncData(state.requireValue.copyWith(useHijriCalendar: enabled));
  }

  Future<void> setActiveTheme(ThemeId id) async {
    await _prefs?.setString(AppConstants.prefsActiveTheme, id.name);
    state = AsyncData(state.requireValue.copyWith(activeThemeId: id));
  }

  Future<void> markAdsRemoved() async {
    await _prefs?.setBool(AppConstants.prefsRemoveAds, true);
    state = AsyncData(state.requireValue.copyWith(adsRemoved: true));
  }
}
