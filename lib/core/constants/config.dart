import 'package:flutter/material.dart';

const double gameWidth = 820.0;
const double gameHeight = 1600.0;

const double ballRadius = gameWidth * 0.02;

const double batWidth = gameWidth * 0.2;
const double batHeight = ballRadius * 2;
const double batStep = gameWidth * 0.1;

final brickWidth = (gameWidth - (brickGutter * (brickColors.length + 1))) / brickColors.length;
const double brickHeight = gameHeight * 0.03;
const double brickGutter = gameWidth * 0.015;
const double difficultyModifier = 1.03;
const int maxLives = 3;
const double powerUpDropChance = 0.15;
const double powerUpSize = gameWidth * 0.07;
const double powerUpFallSpeed = gameHeight * 0.25;
const double largeBatFactor = 1.5;
const double largeBatDuration = 10;
const double multiBallAngle = 0.4;
const double effectsVolume = 0.6;
const double musicVolume = 0.35;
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
