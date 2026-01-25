import 'dart:math';
import 'package:flutter/material.dart';
import '../models/obstacle.dart';
import '../utils/constants.dart';

class ObstacleWidget {
  void paint(Canvas canvas, Obstacle obstacle) {
    final rect = Rect.fromLTWH(obstacle.x, obstacle.y, obstacle.width, obstacle.height);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [GameColors.secondary, GameColors.primary],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    if (obstacle.type == ObstacleType.flying) {
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(obstacle.rotation);
      final box = Rect.fromCenter(
        center: Offset.zero,
        width: obstacle.width,
        height: obstacle.height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(6)),
        paint,
      );
      canvas.restore();
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        paint,
      );
    }

    final pulse = Paint()
      ..color = GameColors.accent.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(3 + sin(obstacle.rotation) * 2), const Radius.circular(8)),
      pulse,
    );
  }
}
