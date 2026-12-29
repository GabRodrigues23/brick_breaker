import 'package:brick_breaker/core/builder/game_app.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The font ships in assets/google_fonts, so it never needs to be downloaded.
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const GameApp());
}
