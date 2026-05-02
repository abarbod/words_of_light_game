import 'package:audioplayers/audioplayers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:words_of_light_game/utils/logger.dart';

part 'audio_service.g.dart';

/// Wraps audioplayers for the small set of game SFX. Tracks whether sound
/// is enabled — silent if not. Music is a separate looped player.
class AudioService {
  AudioService();

  final AudioPlayer _sfx = AudioPlayer(playerId: 'sfx');
  final AudioPlayer _music = AudioPlayer(playerId: 'music');
  bool _soundEnabled = true;
  bool _musicEnabled = true;

  // ignore: avoid_positional_boolean_parameters
  void setSoundEnabled(bool v) => _soundEnabled = v;
  // ignore: avoid_positional_boolean_parameters
  Future<void> setMusicEnabled(bool v) async {
    _musicEnabled = v;
    if (!v) await _music.stop();
  }

  Future<void> playSfx(String assetPath) async {
    if (!_soundEnabled) return;
    try {
      await _sfx.play(AssetSource(assetPath));
    } on Object catch (e) {
      logMessage('sfx failed: $e', name: 'AudioService');
    }
  }

  Future<void> playMusic(String assetPath) async {
    if (!_musicEnabled) return;
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.play(AssetSource(assetPath));
    } on Object catch (e) {
      logMessage('music failed: $e', name: 'AudioService');
    }
  }

  Future<void> stopMusic() async {
    await _music.stop();
  }

  Future<void> dispose() async {
    await _sfx.dispose();
    await _music.dispose();
  }
}

@Riverpod(keepAlive: true)
AudioService audioService(Ref ref) {
  final service = AudioService();
  ref.onDispose(() async {
    await service.dispose();
  });
  return service;
}
