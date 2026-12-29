import 'package:brick_breaker/features/view/overlays/overlay_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OverlayScreen extends StatelessWidget {
  const OverlayScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: const Alignment(0, -0.15),
      padding: const EdgeInsets.symmetric(horizontal: OverlayStyle.horizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OverlayTitle(title),
          const SizedBox(height: 32),
          FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  subtitle,
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: OverlayStyle.subtitleFontSize),
                  textAlign: TextAlign.center,
                ),
              )
              .animate(onPlay: (controller) => controller.repeat())
              .fadeIn(duration: 1.seconds)
              .then()
              .fadeOut(duration: 1.seconds),
        ],
      ),
    );
  }
}

class OverlayTitle extends StatelessWidget {
  const OverlayTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: Theme.of(context).textTheme.headlineLarge!.copyWith(fontSize: OverlayStyle.titleFontSize),
        textAlign: TextAlign.center,
      ),
    ).animate().slideY(duration: 750.ms, begin: -3, end: 0);
  }
}
