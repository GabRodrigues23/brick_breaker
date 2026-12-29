import 'dart:ui';

import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:brick_breaker/core/constants/config.dart';
import 'package:flame/events.dart';

class Bat extends PositionComponent with DragCallbacks, HasGameReference<BrickBreaker> {
  Bat({
    required this.cornerRadius,
    required super.position,
    required super.size,
  }) : super(anchor: Anchor.center, children: [RectangleHitbox()]);

  final Radius cornerRadius;
  TimerComponent? _enlargeTimer;

  final _paint = Paint()
    ..color = const Color(0xff1e6091)
    ..style = PaintingStyle.fill;

  /// Makes the bat larger for [largeBatDuration] seconds; picking another one restarts the time.
  void enlarge() {
    _enlargeTimer?.removeFromParent();
    size.x = batWidth * largeBatFactor;
    position.x = _clampX(position.x);
    _enlargeTimer = TimerComponent(
      period: largeBatDuration,
      removeOnFinish: true,
      onTick: () => size.x = batWidth,
    );
    add(_enlargeTimer!);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size.toSize(), cornerRadius),
      _paint,
    );
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    position.x = _clampX(position.x + event.localDelta.x);
  }

  double _clampX(double x) => x.clamp(size.x / 2, game.width - size.x / 2);

  void moveBy(double dx) {
    add(
      MoveToEffect(
        Vector2(_clampX(position.x + dx), position.y),
        EffectController(duration: 0.1),
      ),
    );
  }
}
