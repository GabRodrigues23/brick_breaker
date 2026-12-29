import 'dart:math' as math;

import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/core/export/components.dart';
import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:brick_breaker/shared/enum/power_up_type.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class PowerUp extends PositionComponent with CollisionCallbacks, HasGameReference<BrickBreaker> {
  PowerUp({required this.type, required super.position})
    : super(
        size: Vector2.all(powerUpSize),
        anchor: Anchor.center,
        children: [RectangleHitbox()],
      );

  final PowerUpType type;

  late final Paint _paint = Paint()..color = type.color;
  final _radius = const Radius.circular(powerUpSize / 4);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      TextComponent(
        text: type.label,
        anchor: Anchor.center,
        position: size / 2,
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.white,
            fontSize: powerUpSize * 0.6,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += powerUpFallSpeed * math.min(dt, maxFrameTime);

    if (position.y - size.y / 2 > game.height) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size.toSize(), _radius), _paint);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is! Bat || isRemoving) return;

    game.applyPowerUp(type);
    removeFromParent();
  }
}
