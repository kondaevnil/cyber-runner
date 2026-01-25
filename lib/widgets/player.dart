import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum PlayerState { idle, running, jumping, doubleJumping, falling }

enum JumpType { none, single, doubleJump }

class Player {
  Player({required this.x, required this.y}) {
    _state = PlayerState.running;
  }

  final double x;
  double y;
  double velocityY = 0;
  PlayerState _state = PlayerState.idle;
  int _runFrame = 0;
  double _runTimer = 0;
  bool _usedDoubleJump = false;

  PlayerState get state => _state;

  JumpType jump({required bool doubleJumpUnlocked}) {
    if (_state == PlayerState.jumping || _state == PlayerState.doubleJumping) {
      if (doubleJumpUnlocked && !_usedDoubleJump) {
        velocityY = GamePhysics.jumpVelocity;
        _state = PlayerState.doubleJumping;
        _usedDoubleJump = true;
        return JumpType.doubleJump;
      }
      return JumpType.none;
    }

    velocityY = GamePhysics.jumpVelocity;
    _state = PlayerState.jumping;
    _usedDoubleJump = false;
    return JumpType.single;
  }

  void update(double deltaTime, double groundY) {
    velocityY += GamePhysics.gravity;
    y += velocityY;

    if (y >= groundY) {
      y = groundY;
      velocityY = 0;
      _state = PlayerState.running;
      _usedDoubleJump = false;
    } else if (velocityY > 0 && _state != PlayerState.doubleJumping) {
      _state = PlayerState.falling;
    }

    _runTimer += deltaTime;
    if (_runTimer >= 0.1) {
      _runTimer = 0;
      _runFrame = (_runFrame + 1) % 4;
    }
  }

  Rect get hitbox => Rect.fromLTWH(
        x + GamePhysics.playerHitboxInset,
        y + GamePhysics.playerHitboxInset,
        GamePhysics.playerWidth - GamePhysics.playerHitboxInset * 2,
        GamePhysics.playerHeight - GamePhysics.playerHitboxInset * 2,
      );

  void paint(Canvas canvas, Paint paint) {
    final rect = Rect.fromLTWH(
      x,
      y,
      GamePhysics.playerWidth,
      GamePhysics.playerHeight,
    );

    final glowPaint = Paint()
      ..color = GameColors.accent.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(2), const Radius.circular(8)),
      glowPaint,
    );

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [GameColors.primary, GameColors.secondary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      bodyPaint,
    );

    if (_state == PlayerState.running) {
      final barHeight = 6.0 + _runFrame.toDouble();
      canvas.drawRect(
        Rect.fromLTWH(x + 6, y + GamePhysics.playerHeight - barHeight - 4, 10, barHeight),
        Paint()..color = GameColors.accent,
      );
    }

    if (_state == PlayerState.jumping || _state == PlayerState.doubleJumping) {
      final spark = Paint()..color = GameColors.accent.withOpacity(0.8);
      canvas.drawCircle(Offset(x + 8, y + GamePhysics.playerHeight - 4), 4, spark);
    }
  }

  List<Offset> landingSquash() {
    if (_state != PlayerState.running) return [];
    return List.generate(3, (index) {
      final dx = -4 + index * 4;
      return Offset(x + GamePhysics.playerWidth / 2 + dx, y + GamePhysics.playerHeight);
    });
  }
}
