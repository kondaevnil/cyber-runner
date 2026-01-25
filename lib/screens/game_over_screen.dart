import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

class GameOverScreen extends StatefulWidget {
  const GameOverScreen({
    super.key,
    required this.score,
    required this.bestScore,
    required this.level,
    required this.onRetry,
    required this.onMenu,
  });

  final int score;
  final int bestScore;
  final int level;
  final VoidCallback onRetry;
  final VoidCallback onMenu;

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dx = (_random.nextDouble() - 0.5) * 6;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: GameColors.background.withOpacity(0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GameColors.primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: GameColors.primary.withOpacity(0.4),
              blurRadius: 18,
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'GAME OVER',
              style: GoogleFonts.orbitron(
                fontSize: 28,
                color: GameColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your Score: ${widget.score}',
              style: GoogleFonts.rajdhani(fontSize: 20, color: Colors.white),
            ),
            Text(
              'Best Score: ${widget.bestScore}',
              style: GoogleFonts.rajdhani(fontSize: 18, color: Colors.white70),
            ),
            Text(
              'Level Reached: ${widget.level}',
              style: GoogleFonts.rajdhani(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GameColors.primary,
                  ),
                  onPressed: widget.onRetry,
                  child: const Text('RETRY'),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: GameColors.accent,
                    side: const BorderSide(color: GameColors.accent),
                  ),
                  onPressed: widget.onMenu,
                  child: const Text('MENU'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
