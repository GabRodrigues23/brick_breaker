import 'package:flutter/material.dart';

const double gameWidth = 820.0;
const double gameHeight = 1600.0;

const double ballRadius = gameWidth * 0.02;

const double batWidth = gameWidth * 0.2;
const double batHeight = ballRadius * 2;
const double batSpeed = gameWidth * 1.2;
const double batResponsiveness = 14;

final brickWidth = (gameWidth - (brickGutter * (brickColors.length + 1))) / brickColors.length;
const double brickHeight = gameHeight * 0.03;
const double brickGutter = gameWidth * 0.015;
const double difficultyModifier = 1.03;
const double maxBallSpeed = gameHeight * 0.5;
const double maxFrameTime = 1 / 30;
const brickColors = [
  Color(0xfff94144),
  Color(0xfff3722c),
  Color(0xfff8961e),
  Color(0xfff9844a),
  Color(0xfff9c74f),
  Color(0xff90be6d),
  Color(0xff43aa8b),
  Color(0xff4d908e),
  Color(0xff277da1),
  Color(0xff577590),
];
