import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/core/export/components.dart';
import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:brick_breaker/shared/enum/game_state.dart';
import 'package:brick_breaker/shared/enum/power_up_type.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

BrickBreaker _newGame() {
  final game = BrickBreaker()..onGameResize(Vector2(gameWidth, gameHeight));
  for (final state in PlayState.values) {
    game.overlays.addEntry(state.name, (context, game) => const SizedBox());
  }
  return game;
}

Iterable<T> _alive<T extends Component>(BrickBreaker game) =>
    game.world.children.query<T>().where((c) => !c.isRemoving);

Future<void> _start(BrickBreaker game) async {
  game.startGame();
  await game.ready();
}

void main() {
  group('start and lives', () {
    testWithGame<BrickBreaker>('startGame creates ball, bat, bricks and full lives', _newGame, (game) async {
      await _start(game);

      expect(game.playState, PlayState.playing);
      expect(game.lives.value, maxLives);
      expect(game.world.children.query<Ball>(), hasLength(1));
      expect(game.world.children.query<Bat>(), hasLength(1));
      expect(game.world.children.query<Brick>(), hasLength(brickColors.length * 5));
    });

    testWithGame<BrickBreaker>('losing the last ball costs one life and respawns the ball', _newGame, (game) async {
      await _start(game);

      game.world.children.query<Ball>().single.removeFromParent();
      game.onBallLost();
      await game.ready();

      expect(game.lives.value, maxLives - 1);
      expect(game.playState, PlayState.playing);
      expect(_alive<Ball>(game), hasLength(1));
    });

    testWithGame<BrickBreaker>('game is lost only when lives reach zero', _newGame, (game) async {
      await _start(game);

      for (var i = 0; i < maxLives; i++) {
        expect(game.playState, PlayState.playing);
        game.world.children.query<Ball>().forEach((ball) => ball.removeFromParent());
        game.onBallLost();
        await game.ready();
      }

      expect(game.lives.value, 0);
      expect(game.playState, PlayState.lost);
    });

    testWithGame<BrickBreaker>('losing one of several balls does not cost a life', _newGame, (game) async {
      await _start(game);
      game.applyPowerUp(PowerUpType.multiBall);
      await game.ready();
      expect(game.world.children.query<Ball>(), hasLength(3));

      game.world.children.query<Ball>().first.removeFromParent();
      game.onBallLost();

      expect(game.lives.value, maxLives);
      expect(_alive<Ball>(game), hasLength(2));
    });
  });

  group('victory', () {
    testWithGame<BrickBreaker>('wins when the last two bricks are hit in the same frame', _newGame, (game) async {
      await _start(game);
      final ball = game.world.children.query<Ball>().single;
      final bricks = game.world.children.query<Brick>();
      for (final brick in bricks.skip(2)) {
        brick.removeFromParent();
      }
      await game.ready();

      for (final brick in game.world.children.query<Brick>()) {
        brick.onCollisionStart({Vector2.zero()}, ball);
      }
      await game.ready();

      expect(game.playState, PlayState.won);
      expect(game.score.value, 2);
    });

    testWithGame<BrickBreaker>('a brick ignores collisions that are not with a ball', _newGame, (game) async {
      await _start(game);
      final brick = game.world.children.query<Brick>().first;
      final bat = game.world.children.query<Bat>().single;

      brick.onCollisionStart({Vector2.zero()}, bat);

      expect(brick.isRemoving, isFalse);
      expect(game.score.value, 0);
    });
  });

  group('ball physics', () {
    testWithGame<BrickBreaker>('speed never exceeds the maximum after hitting a brick', _newGame, (game) async {
      await _start(game);
      final ball = game.world.children.query<Ball>().single;
      final brick = game.world.children.query<Brick>().first;
      ball.velocity.setValues(maxBallSpeed, maxBallSpeed);

      ball.onCollisionStart({Vector2.zero()}, brick);

      expect(ball.velocity.length, lessThanOrEqualTo(maxBallSpeed + 1e-6));
    });

    testWithGame<BrickBreaker>('hitting a brick from above always sends the ball up', _newGame, (game) async {
      await _start(game);
      final ball = game.world.children.query<Ball>().single;
      final brick = game.world.children.query<Brick>().first;
      ball.position.setValues(brick.position.x, brick.position.y - brick.size.y);

      for (var i = 0; i < 2; i++) {
        ball.velocity.setValues(10, i == 0 ? 300 : -300);
        ball.onCollisionStart({Vector2.zero()}, brick);
        expect(ball.velocity.y, isNegative);
      }
    });
  });

  group('bat', () {
    testWithGame<BrickBreaker>('large bat grows, stays inside the play area and shrinks after the time', _newGame, (
      game,
    ) async {
      await _start(game);
      final bat = game.world.children.query<Bat>().single;
      bat.position.x = game.width - batWidth / 2;

      game.applyPowerUp(PowerUpType.largeBat);
      await game.ready();

      expect(bat.size.x, batWidth * largeBatFactor);
      expect(bat.position.x + bat.size.x / 2, lessThanOrEqualTo(game.width));

      game.update(largeBatDuration + 0.1);
      expect(bat.size.x, batWidth);
    });
  });

  group('power-ups', () {
    testWithGame<BrickBreaker>('multi-ball adds two balls from the current ball', _newGame, (game) async {
      await _start(game);

      game.applyPowerUp(PowerUpType.multiBall);
      await game.ready();

      expect(game.world.children.query<Ball>(), hasLength(3));
    });

    testWithGame<BrickBreaker>('catching a power-up with the bat applies it and removes it', _newGame, (game) async {
      await _start(game);
      final bat = game.world.children.query<Bat>().single;
      final powerUp = PowerUp(type: PowerUpType.largeBat, position: bat.position.clone());
      game.world.add(powerUp);
      await game.ready();

      powerUp.onCollisionStart({Vector2.zero()}, bat);
      await game.ready();

      expect(bat.size.x, batWidth * largeBatFactor);
      expect(powerUp.isMounted, isFalse);
    });

    testWithGame<BrickBreaker>('power-ups are cleared when a life is lost', _newGame, (game) async {
      await _start(game);
      game.world.add(PowerUp(type: PowerUpType.multiBall, position: Vector2(100, 100)));
      await game.ready();

      game.world.children.query<Ball>().single.removeFromParent();
      game.onBallLost();
      await game.ready();

      expect(game.world.children.query<PowerUp>(), isEmpty);
    });
  });

  group('pause', () {
    testWithGame<BrickBreaker>('pause, resume and restart change the state and the engine', _newGame, (game) async {
      await _start(game);

      game.pauseGame();
      expect(game.playState, PlayState.paused);
      expect(game.paused, isTrue);

      game.resumeGame();
      expect(game.playState, PlayState.playing);
      expect(game.paused, isFalse);

      game.pauseGame();
      game.restartGame();
      await game.ready();
      expect(game.playState, PlayState.playing);
      expect(game.paused, isFalse);
      expect(game.lives.value, maxLives);
    });
  });
}
