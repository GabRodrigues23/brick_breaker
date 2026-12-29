import 'dart:async';
import 'dart:math' as math;

import 'package:brick_breaker/core/audio/game_audio.dart';
import 'package:brick_breaker/shared/enum/game_sound.dart';
import 'package:brick_breaker/shared/enum/game_state.dart';
import 'package:brick_breaker/shared/enum/power_up_type.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/config.dart';
import '../export/components.dart';

class BrickBreaker extends FlameGame with HasCollisionDetection, KeyboardEvents, TapCallbacks, DragCallbacks {
  BrickBreaker({GameAudio? audio})
    : audio = audio ?? GameAudio(),
      super(
        camera: CameraComponent.withFixedResolution(
          width: gameWidth,
          height: gameHeight,
        ),
      );

  final GameAudio audio;
  final ValueNotifier<int> score = ValueNotifier(0);
  final ValueNotifier<int> lives = ValueNotifier(maxLives);
  final rand = math.Random();
  double get width => size.x;
  double get height => size.y;

  late PlayState _playState;
  PlayState get playState => _playState;
  set playState(PlayState playState) {
    _playState = playState;
    switch (playState) {
      case PlayState.start:
        overlays.add(playState.name);
      case PlayState.lost:
        overlays.add(playState.name);
        audio.stopMusic();
        audio.play(GameSound.gameOver);
      case PlayState.won:
        overlays.add(playState.name);
        audio.stopMusic();
        audio.play(GameSound.win);
      case PlayState.playing:
        overlays.remove(PlayState.start.name);
        overlays.remove(PlayState.lost.name);
        overlays.remove(PlayState.won.name);
        overlays.remove(PlayState.paused.name);
        resumeEngine();
        audio.playMusic();
      case PlayState.paused:
        overlays.add(PlayState.paused.name);
        pauseEngine();
        audio.pauseMusic();
    }
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();

    await audio.load();
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(PlayArea());
    playState = PlayState.start;
  }

  void startGame() {
    if (playState == PlayState.playing) return;

    world.removeAll(world.children.query<Ball>());
    world.removeAll(world.children.query<Bat>());
    world.removeAll(world.children.query<Brick>());
    world.removeAll(world.children.query<PowerUp>());

    playState = PlayState.playing;
    score.value = 0;
    lives.value = maxLives;

    world.add(_createBall());

    world.add(
      Bat(
        size: Vector2(batWidth, batHeight),
        cornerRadius: const Radius.circular(ballRadius / 2),
        position: Vector2(width / 2, height * 0.95),
      ),
    );

    world.addAll([
      for (var i = 0; i < brickColors.length; i++)
        for (var j = 1; j <= 5; j++)
          Brick(
            position: Vector2(
              (i + 0.5) * brickWidth + (i + 1) * brickGutter,
              (j + 2.0) * brickHeight + j * brickGutter,
            ),
            color: brickColors[i],
          ),
    ]);
  }

  Ball _createBall() {
    return Ball(
      difficultyModifier: difficultyModifier,
      radius: ballRadius,
      position: size / 2,
      velocity: Vector2(
        (rand.nextDouble() - 0.5) * width,
        height * 0.2,
      ).normalized()..scale(height / 4),
    );
  }

  /// Called when a ball falls out of the play area. Only costs a life when it was the last one.
  void onBallLost() {
    if (world.children.query<Ball>().any((ball) => !ball.isRemoving)) return;
    loseLife();
  }

  void loseLife() {
    if (playState != PlayState.playing) return;

    world.removeAll(world.children.query<PowerUp>());
    lives.value--;
    if (lives.value > 0) {
      audio.play(GameSound.lostLife);
      world.add(_createBall());
    } else {
      playState = PlayState.lost;
    }
  }

  void maybeDropPowerUp(Vector2 position) {
    if (rand.nextDouble() >= powerUpDropChance) return;

    final type = PowerUpType.values[rand.nextInt(PowerUpType.values.length)];
    world.add(PowerUp(type: type, position: position.clone()));
  }

  void applyPowerUp(PowerUpType type) {
    audio.play(GameSound.powerUp);
    switch (type) {
      case PowerUpType.largeBat:
        world.children.query<Bat>().firstOrNull?.enlarge();
      case PowerUpType.multiBall:
        _splitBall();
    }
  }

  /// Adds two balls going out at an angle from a ball that is still in play.
  void _splitBall() {
    final source = world.children.query<Ball>().where((ball) => !ball.isRemoving).firstOrNull;
    if (source == null) return;

    for (final angle in [-multiBallAngle, multiBallAngle]) {
      world.add(
        Ball(
          difficultyModifier: difficultyModifier,
          radius: ballRadius,
          position: source.position.clone(),
          velocity: source.velocity.clone()..rotate(angle),
        ),
      );
    }
  }

  void pauseGame() {
    if (playState == PlayState.playing) playState = PlayState.paused;
  }

  void resumeGame() {
    if (playState == PlayState.paused) playState = PlayState.playing;
  }

  void restartGame() {
    resumeEngine();
    playState = PlayState.start;
    startGame();
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);

    if (playState != PlayState.playing) {
      startGame();
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    super.onKeyEvent(event, keysPressed);

    if (event is KeyUpEvent) return KeyEventResult.ignored;

    final bat = world.children.query<Bat>().firstOrNull;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        bat?.moveBy(-batStep);
      case LogicalKeyboardKey.arrowRight:
        bat?.moveBy(batStep);
      case LogicalKeyboardKey.keyM:
        audio.toggleMute();
      case LogicalKeyboardKey.space:
      case LogicalKeyboardKey.enter:
        startGame();
    }
    return KeyEventResult.handled;
  }

  @override
  void onRemove() {
    audio.dispose();
    super.onRemove();
  }

  @override
  Color backgroundColor() => const Color(0xfff2e8cf);
}

// TODO: adjust velocity from Bat Movement with Keys
// TODO: powerups funcionality (large bat, multiple balls)
// TODO: pause menu
// TODO: sound implementation (music theme and effects[ball hitting bat, ball hitting corners, ball hitting bricks, victory and gameover])
