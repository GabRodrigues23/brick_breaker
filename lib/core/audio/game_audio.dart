import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/shared/enum/game_sound.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

/// Sound effects and background music. Audio problems (missing plugin, blocked
/// autoplay, unsupported platform) are logged and never break the game.
class GameAudio {
  static const String _music = 'music.wav';

  bool muted = false;
  bool _musicStarted = false;

  Future<void> load() async {
    await _guard(() async {
      await FlameAudio.audioCache.loadAll([...GameSound.values.map((s) => s.file), _music]);
      FlameAudio.bgm.initialize();
    });
  }

  void play(GameSound sound) {
    if (muted) return;
    _guard(() => FlameAudio.play(sound.file, volume: effectsVolume));
  }

  /// Starts the music, or resumes it when it was paused.
  void playMusic() {
    if (muted) return;
    if (_musicStarted) {
      _guard(() => FlameAudio.bgm.resume());
    } else {
      _musicStarted = true;
      _guard(() => FlameAudio.bgm.play(_music, volume: musicVolume));
    }
  }

  void pauseMusic() {
    _guard(() => FlameAudio.bgm.pause());
  }

  void stopMusic() {
    _musicStarted = false;
    _guard(() => FlameAudio.bgm.stop());
  }

  void toggleMute() {
    muted = !muted;
    if (muted) {
      pauseMusic();
    } else if (_musicStarted) {
      _guard(() => FlameAudio.bgm.resume());
    }
  }

  void dispose() {
    _guard(() => FlameAudio.bgm.dispose());
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Audio error: $error');
    }
  }
}
