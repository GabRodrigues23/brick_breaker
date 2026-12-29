import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/core/export/components.dart';
import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:brick_breaker/shared/enum/game_state.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Brick extends RectangleComponent with CollisionCallbacks, HasGameReference<BrickBreaker> {
  Brick({required super.position, required Color color})
    : super(
        size: Vector2(brickWidth, brickHeight),
        anchor: Anchor.center,
        paint: Paint()
          ..color = color
          ..style = PaintingStyle.fill,
        children: [RectangleHitbox()],
      );

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is! Ball || isRemoving) return;
    removeFromParent();
    game.score.value++;
    game.maybeDropPowerUp(position);

    final remaining = game.world.children.query<Brick>().where((b) => !b.isRemoving);
    if (remaining.isEmpty && game.playState == PlayState.playing) {
      game.playState = PlayState.won;
      game.world.removeAll(game.world.children.query<Ball>());
      game.world.removeAll(game.world.children.query<Bat>());
      game.world.removeAll(game.world.children.query<PowerUp>());
    }
  }
}
