import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class BackgroundLayer {
  BackgroundLayer({required this.speed}) : offset = 0;

  final double speed;
  double offset;
}

class BackgroundPainter {
  BackgroundPainter() {
    layers = [
      BackgroundLayer(speed: 0.5),
      BackgroundLayer(speed: 0.8),
      BackgroundLayer(speed: 1.0),
    ];
  }

  late final List<BackgroundLayer> layers;

  void update(double deltaTime, double gameSpeed, double width) {
    for (final layer in layers) {
      layer.offset -= gameSpeed * layer.speed * deltaTime * 60;
      if (layer.offset <= -width) {
        layer.offset += width;
      }
    }
  }

  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = GameColors.background;
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    _paintBuildings(canvas, size, layers[0]);
    _paintNeonSigns(canvas, size, layers[1]);
    _paintRoad(canvas, size, layers[2]);

    _paintScanLines(canvas, size);
  }

  void _paintBuildings(Canvas canvas, Size size, BackgroundLayer layer) {
    final paint = Paint()..color = GameColors.secondary.withOpacity(0.4);
    final baseY = size.height * 0.55;
    final width = size.width;
    for (int i = 0; i < 8; i++) {
      final x = (i * 120.0 + layer.offset) % width;
      final h = 80.0 + (i % 3) * 50.0;
      final rect = Rect.fromLTWH(x, baseY - h, 90, h);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), paint);
    }
  }

  void _paintNeonSigns(Canvas canvas, Size size, BackgroundLayer layer) {
    final paint = Paint()
      ..color = GameColors.primary.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final width = size.width;
    for (int i = 0; i < 6; i++) {
      final x = (i * 160 + layer.offset * 1.2) % width;
      final y = size.height * 0.25 + (i % 2) * 40;
      canvas.drawRect(Rect.fromLTWH(x, y, 70, 10), paint);
    }
  }

  void _paintRoad(Canvas canvas, Size size, BackgroundLayer layer) {
    final paint = Paint()..color = GameColors.platform;
    final roadHeight = size.height * 0.18;
    final rect = Rect.fromLTWH(0, size.height - roadHeight, size.width, roadHeight);
    canvas.drawRect(rect, paint);

    final linePaint = Paint()
      ..color = GameColors.accent.withOpacity(0.4)
      ..strokeWidth = 2;
    for (int i = 0; i < 10; i++) {
      final x = (i * 120 + layer.offset * 1.6) % size.width;
      canvas.drawLine(
        Offset(x, size.height - roadHeight + 10),
        Offset(x + 60, size.height - roadHeight + 10),
        linePaint,
      );
    }
  }

  void _paintScanLines(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.04);
    for (double y = 0; y < size.height; y += 6) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1.5), paint);
    }
  }
}
