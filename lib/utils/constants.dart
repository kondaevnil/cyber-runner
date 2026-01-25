import 'package:flutter/material.dart';

class GameColors {
  static const primary = Color(0xFFFF006E);
  static const secondary = Color(0xFF8338EC);
  static const background = Color(0xFF0A0E27);
  static const accent = Color(0xFF00F5FF);
  static const platform = Color(0xFF1A1A2E);
}

class GamePhysics {
  static const double gravity = 0.6;
  static const double jumpVelocity = -12.0;
  static const double playerWidth = 40;
  static const double playerHeight = 60;
  static const double playerHitboxInset = 5;
}

class GameRules {
  static const int scoreToUnlockDoubleJump = 100;
  static const int scorePerSpeedIncrease = 100;
  static const double speedIncrease = 0.3;
  static const int winLevel = 5;
}

class GameDifficulty {
  static const String easy = 'easy';
  static const String normal = 'normal';
  static const String hard = 'hard';
}
