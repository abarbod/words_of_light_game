import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

part 'high_score_provider.g.dart';

@Riverpod(keepAlive: true)
class HighScore extends _$HighScore {
  SharedPreferences? _prefs;

  @override
  Future<int> build() async {
    _prefs = await SharedPreferences.getInstance();
    return _prefs!.getInt(AppConstants.prefsHighScore) ?? 0;
  }

  /// Persist `score` if it beats the current high score.
  /// Returns true iff a new high score was recorded.
  Future<bool> submit(int score) async {
    _prefs ??= await SharedPreferences.getInstance();
    final current = state.value ?? 0;
    if (score <= current) return false;
    await _prefs!.setInt(AppConstants.prefsHighScore, score);
    state = AsyncData(score);
    return true;
  }

  Future<void> reset() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt(AppConstants.prefsHighScore, 0);
    state = const AsyncData(0);
  }
}
