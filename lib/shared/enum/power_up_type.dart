import 'dart:ui';

enum PowerUpType {
  largeBat('G', Color(0xff43aa8b)),
  multiBall('M', Color(0xfff3722c));

  final String label;
  final Color color;
  const PowerUpType(this.label, this.color);
}
