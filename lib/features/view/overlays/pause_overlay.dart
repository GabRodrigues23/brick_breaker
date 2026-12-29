import 'package:brick_breaker/core/game/brick_breaker.dart';
import 'package:brick_breaker/features/view/overlays/overlay_screen.dart';
import 'package:brick_breaker/features/view/overlays/overlay_style.dart';
import 'package:flutter/material.dart';

class PauseOverlayScreen extends StatelessWidget {
  final BrickBreaker game;

  const PauseOverlayScreen({
    super.key,
    required this.title,
    required this.game,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(OverlayStyle.buttonRadius));
    const labelStyle = TextStyle(fontSize: OverlayStyle.buttonFontSize);

    return Container(
      alignment: const Alignment(0, -0.15),
      padding: const EdgeInsets.symmetric(horizontal: OverlayStyle.horizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OverlayTitle(title),
          const SizedBox(height: 48),
          SizedBox(
            width: OverlayStyle.buttonWidth,
            height: OverlayStyle.buttonHeight,
            child: ElevatedButton.icon(
              onPressed: game.resumeGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: OverlayStyle.primary,
                foregroundColor: OverlayStyle.onPrimary,
                shape: shape,
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: OverlayStyle.buttonIconSize),
              label: const Text('CONTINUAR', style: labelStyle),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: OverlayStyle.buttonWidth,
            height: OverlayStyle.buttonHeight,
            child: OutlinedButton.icon(
              onPressed: game.restartGame,
              style: OutlinedButton.styleFrom(
                foregroundColor: OverlayStyle.secondary,
                side: const BorderSide(color: OverlayStyle.secondary, width: 4),
                shape: shape,
              ),
              icon: const Icon(Icons.refresh_rounded, size: OverlayStyle.buttonIconSize),
              label: const Text('REINICIAR', style: labelStyle),
            ),
          ),
        ],
      ),
    );
  }
}
