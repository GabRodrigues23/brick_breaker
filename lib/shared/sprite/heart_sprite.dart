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

  @override
  Widget build(BuildContext context) {
    const int totalCols = 3;
    const int totalRows = 4;

    final double width = size;
    final double heigth = size;

    return SizedBox(
      width: width,
      height: heigth,
      child: ClipRRect(
        child: OverflowBox(
          minWidth: width * totalCols,
          maxWidth: width * totalCols,
          minHeight: heigth * totalRows,
          maxHeight: heigth * totalRows,
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: Offset(-width, -type.rowIndex * heigth),
            child: Image.asset(
              assetPath,
              width: width * totalCols,
              height: heigth * totalRows,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
          ),
        ),
      ),
    );
  }
}
