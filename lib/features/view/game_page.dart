import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:brick_breaker/features/view/overlays/overlay_screen.dart';
import 'package:brick_breaker/features/view/overlays/pause_overlay.dart';
import 'package:brick_breaker/features/view/widgets/life_counter.dart';
import 'package:brick_breaker/features/view/widgets/score_card.dart';
import 'package:brick_breaker/shared/enum/game_state.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final BrickBreaker game;

  @override
  void initState() {
    super.initState();
    game = BrickBreaker();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xffa9d6e5), Color(0xfff2e8cf)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Column(
                children: [
                  ScoreCard(score: game.score),
                  LifeCounter(
                    life: game.lives,
                    maxLife: maxLives,
                    heartSize: 32,
                  ),
                  Expanded(
                    child: FittedBox(
                      child: SizedBox(
                        width: gameWidth,
                        height: gameHeight,
                        child: GameWidget<BrickBreaker>(
                          game: game,
                          initialActiveOverlays: const ['start'],
                          overlayBuilderMap: {
                            PlayState.start.name: (context, game) => OverlayScreen(
                              title: 'TAP TO PLAY',
                              subtitle: 'Use arrow keys or swipe',
                            ),
                            PlayState.lost.name: (context, game) => OverlayScreen(
                              title: 'G A M E   O V E R',
                              subtitle: 'Tap to Play Again',
                            ),
                            PlayState.won.name: (context, game) => OverlayScreen(
                              title: 'Y O U   W O N ! ! !',
                              subtitle: 'Tap to Play Again',
                            ),
                            PlayState.paused.name: (context, game) => PauseOverlayScreen(
                              title: 'P A U S E',
                              game: game,
                            ),
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
