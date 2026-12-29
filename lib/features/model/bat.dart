import 'dart:math' as math;
import 'dart:ui';

import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class Bat extends PositionComponent with HasGameReference<BrickBreaker> {
  Bat({
    required this.cornerRadius,
    required super.position,
    required super.size,
  }) : super(anchor: Anchor.center, children: [RectangleHitbox()]);

  final Radius cornerRadius;
  double _velocityX = 0;

  final _paint = Paint()
    ..color = const Color(0xff1e6091)
    ..style = PaintingStyle.fill;

  @override
  void update(double dt) {
    super.update(dt);
    final target = game.batDirection * batSpeed;
    _velocityX += (target - _velocityX) * math.min(1.0, batResponsiveness * dt);
    if (target == 0 && _velocityX.abs() < 1) _velocityX = 0;
    position.x = _clampX(position.x + _velocityX * dt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size.toSize(), cornerRadius),
      _paint,
    );
  }

  void dragBy(double dx) {
    position.x = _clampX(position.x + dx);
  }

  double _clampX(double x) => x.clamp(size.x / 2, game.width - size.x / 2);
}
