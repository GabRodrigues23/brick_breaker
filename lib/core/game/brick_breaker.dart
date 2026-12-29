import 'dart:async';
import 'dart:math' as math;

import 'package:brick_breaker/shared/enum/game_state.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/config.dart';
import '../export/components.dart';

class BrickBreaker extends FlameGame with HasCollisionDetection, KeyboardEvents, TapCallbacks, DragCallbacks {
  BrickBreaker()
    : super(
        camera: CameraComponent.withFixedResolution(
          width: gameWidth,
          height: gameHeight,
        ),
      );

  final ValueNotifier<int> score = ValueNotifier(0);
  final ValueNotifier<int> lives = ValueNotifier(3);
  final rand = math.Random();
  double batDirection = 0;
  double get width => size.x;
  double get height => size.y;

  late PlayState _playState;
  PlayState get playState => _playState;
  set playState(PlayState playState) {
    _playState = playState;
    switch (playState) {
      case PlayState.start:
      case PlayState.lost:
      case PlayState.won:
        overlays.add(playState.name);
      case PlayState.playing:
        overlays.remove(PlayState.start.name);
        overlays.remove(PlayState.lost.name);
        overlays.remove(PlayState.won.name);
        overlays.remove(PlayState.paused.name);
        resumeEngine();
      case PlayState.paused:
        overlays.add(PlayState.paused.name);
        pauseEngine();
    }
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();

    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(PlayArea());
    playState = PlayState.start;
  }

  void startGame() {
    if (playState == PlayState.playing) return;

    world.removeAll(world.children.query<Ball>());
    world.removeAll(world.children.query<Bat>());
    world.removeAll(world.children.query<Brick>());

    playState = PlayState.playing;
    score.value = 0;
    lives.value = 3;

    world.add(
      Ball(
        difficultyModifier: difficultyModifier,
        radius: ballRadius,
        position: size / 2,
        velocity: Vector2(
          (rand.nextDouble() - 0.5) * width,
          height * 0.2,
        ).normalized()..scale(height / 4),
      ),
    );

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
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);

    final bat = world.children.query<Bat>().firstOrNull;
    if (bat == null || playState != PlayState.playing) return;

    final start = camera.globalToLocal(event.canvasStartPosition);
    final end = camera.globalToLocal(event.canvasEndPosition);
    bat.dragBy(end.x - start.x);
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    super.onKeyEvent(event, keysPressed);

    batDirection =
        (keysPressed.contains(LogicalKeyboardKey.arrowRight) ? 1 : 0) -
        (keysPressed.contains(LogicalKeyboardKey.arrowLeft) ? 1 : 0);

    if (event is KeyUpEvent) return KeyEventResult.ignored;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.space:
      case LogicalKeyboardKey.enter:
        startGame();
    }
    return KeyEventResult.handled;
  }

  @override
  Color backgroundColor() => const Color(0xfff2e8cf);
}

// TODO: life counter
// TODO: adjust velocity from Bat Movement with Keys
// TODO: powerups funcionality (large bat, multiple balls)
// TODO: pause menu
// TODO: sound implementation (music theme and effects[ball hitting bat, ball hitting corners, ball hitting bricks, victory and gameover])
