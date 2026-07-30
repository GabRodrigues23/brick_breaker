import 'package:brick_breaker/shared/enum/game_state.dart';
import 'package:flutter/material.dart';

class GameViewModel extends ChangeNotifier {
  PlayState _state = PlayState.start;

  PlayState get state => _state;
  bool get isStart => _state == PlayState.start;
  bool get isPlaying => _state == PlayState.playing;
  bool get isPaused => _state == PlayState.paused;
  bool get isWon => _state == PlayState.won;
  bool get isLos => _state == PlayState.lost;

  VoidCallback? onResetGame;
  VoidCallback? onPauseEngine;
  VoidCallback? onResumeEngine;

  void startGame() {
    _state = PlayState.playing;
    notifyListeners();
    onResumeEngine?.call();
  }

  void pauseGame() {
    if (_state == PlayState.playing) {
      _state = PlayState.paused;
      notifyListeners();
      onPauseEngine?.call();
    }
  }

  void resumeGame() {
    if (_state == PlayState.paused) {
      _state = PlayState.playing;
      notifyListeners();
      onResumeEngine?.call();
    }
  }

  void restartGame() {
    _state = PlayState.playing;
    notifyListeners();
    onResetGame?.call();
    onResumeEngine?.call();
  }

  void triggerWin() {
    if (_state == PlayState.playing) {
      _state = PlayState.won;
      notifyListeners();
      onPauseEngine?.call();
    }
  }

  void triggerGameOver() {
    if (_state == PlayState.playing) {
      _state = PlayState.lost;
      notifyListeners();
      onPauseEngine?.call();
    }
  }
}
