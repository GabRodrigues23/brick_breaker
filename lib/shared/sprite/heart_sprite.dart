import 'package:brick_breaker/shared/enum/heart_type.dart';
import 'package:flutter/material.dart';

class HeartSprite extends StatelessWidget {
  final HeartType type;
  final double size;
  final String assetPath;
  const HeartSprite({
    super.key,
    required this.type,
    required this.size,
    required this.assetPath,
  });

  static const double _sheetSize = 100;
  static const double _heartSize = 10;
  static const double _heartLeft = 33;
  static const List<double> _rowTops = [24, 37, 49, 62];

  @override
  Widget build(BuildContext context) {
    final int scale = (size / _heartSize).floor().clamp(1, 1000);
    final double drawn = _heartSize * scale;

    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: SizedBox(
          width: drawn,
          height: drawn,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: _sheetSize * scale,
              maxWidth: _sheetSize * scale,
              minHeight: _sheetSize * scale,
              maxHeight: _sheetSize * scale,
              child: Transform.translate(
                offset: Offset(-_heartLeft * scale, -_rowTops[type.rowIndex] * scale),
                child: Image.asset(
                  assetPath,
                  width: _sheetSize * scale,
                  height: _sheetSize * scale,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
