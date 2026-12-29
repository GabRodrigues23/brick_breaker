import 'package:flutter/material.dart';

/// Sizes are in game units: the overlays are scaled together with the game by
/// the FittedBox, so they are large to stay readable on small screens.
class OverlayStyle {
  const OverlayStyle._();

  static const double horizontalPadding = 40;
  static const double titleFontSize = 56;
  static const double subtitleFontSize = 26;
  static const double buttonWidth = 600;
  static const double buttonHeight = 120;
  static const double buttonFontSize = 32;
  static const double buttonIconSize = 48;
  static const double buttonRadius = 24;

  static const Color primary = Color(0xff1e6091);
  static const Color onPrimary = Colors.white;
  static const Color secondary = Color(0xff184e77);
}
