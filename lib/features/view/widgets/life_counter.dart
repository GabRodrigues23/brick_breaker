import 'package:brick_breaker/core/constants/config.dart';
import 'package:brick_breaker/shared/enum/heart_type.dart';
import 'package:brick_breaker/shared/sprite/heart_sprite.dart';
import 'package:flutter/material.dart';

class LifeCounter extends StatelessWidget {
  final ValueNotifier<int> life;
  final int maxLife;
  final double heartSize;
  final String assetPath;

  const LifeCounter({
    super.key,
    required this.life,
    this.maxLife = maxLives,
    this.heartSize = 28.0,
    this.assetPath = 'assets/images/sprites/heart.png',
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: life,
      builder: (context, currentLife, child) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              maxLife,
              (index) {
                final HeartType type = index < currentLife ? HeartType.full : HeartType.empty;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3.0),
                  child: HeartSprite(
                    type: type,
                    size: heartSize,
                    assetPath: assetPath,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
