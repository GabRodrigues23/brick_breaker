import 'dart:math' as math;

import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/core/export/components.dart';
import 'package:brick_breaker/shared/enum/game_sound.dart';
import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Ball extends CircleComponent with CollisionCallbacks, HasGameReference<BrickBreaker> {
  Ball({
    required this.velocity,
    required super.position,
    required double radius,
    required this.difficultyModifier,
  }) : super(
         radius: radius,
         anchor: Anchor.center,
         paint: Paint()
           ..color = const Color(0xff1e6091)
           ..style = PaintingStyle.fill,
         children: [CircleHitbox()],
       );

  final Vector2 velocity;
  final double difficultyModifier;

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * math.min(dt, maxFrameTime);
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is PlayArea) {
      if (intersectionPoints.first.y <= 0) {
        velocity.y = velocity.y.abs();
        game.audio.play(GameSound.wall);
      } else if (intersectionPoints.first.x <= 0) {
        velocity.x = velocity.x.abs();
        game.audio.play(GameSound.wall);
      } else if (intersectionPoints.first.x >= game.width) {
        velocity.x = -velocity.x.abs();
        game.audio.play(GameSound.wall);
      } else if (intersectionPoints.first.y >= game.height) {
        if (isRemoving) return;
        removeFromParent();
        game.onBallLost();
      }
    } else if (other is Bat) {
      game.audio.play(GameSound.bat);
      velocity.y = -velocity.y.abs();
      velocity.x = velocity.x + (position.x - other.position.x) / other.size.x * game.width * 0.3;
      _limitSpeed();
    } else if (other is Brick) {
      game.audio.play(GameSound.brick);
      if (position.y < other.position.y - other.size.y / 2) {
        velocity.y = -velocity.y.abs();
      } else if (position.y > other.position.y + other.size.y / 2) {
        velocity.y = velocity.y.abs();
      } else if (position.x < other.position.x) {
        velocity.x = -velocity.x.abs();
      } else {
        velocity.x = velocity.x.abs();
      }
      velocity.setFrom(velocity * difficultyModifier);
      _limitSpeed();
    }
  }

  void _limitSpeed() {
    if (velocity.length > maxBallSpeed) {
      velocity.scaleTo(maxBallSpeed);
    }
  }
}
