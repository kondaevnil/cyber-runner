import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../services/rustore_service.dart';
import '../utils/constants.dart';
import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  String _difficulty = GameDifficulty.normal;
  int _bestScore = 0;
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final storage = StorageService.instance;
    _difficulty = storage.lastDifficulty;
    _bestScore = storage.bestScore;
    _soundEnabled = storage.soundEnabled;
    AudioService.instance.setEnabled(_soundEnabled);
    setState(() {});
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _startGame() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          initialDifficulty: _difficulty,
        ),
      ),
    );
  }

  Future<void> _checkForUpdates() async {
    if (!RuStoreService.instance.isSupported) {
      _showSnack('Проверка обновлений доступна только на Android');
      return;
    }
    try {
      final available = await RuStoreService.instance.checkForUpdate();
      if (!mounted) {
        return;
      }
      if (!available) {
        _showSnack('Обновлений нет');
        return;
      }
      final resultCode = await RuStoreService.instance.startFlexibleUpdate();
      if (!mounted) {
        return;
      }
      if (resultCode == 0) {
        _showSnack('Обновление отменено');
      } else {
        _showSnack('Загрузка обновления началась');
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showSnack('Ошибка проверки обновлений');
    }
  }

  Future<void> _requestReview() async {
    if (!RuStoreService.instance.isSupported) {
      _showSnack('Отзывы доступны только на Android');
      return;
    }
    try {
      final launched = await RuStoreService.instance.requestAndLaunchReview();
      if (!mounted) {
        return;
      }
      if (!launched) {
        _showSnack('Не удалось показать форму отзыва');
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showSnack('Ошибка запуска формы отзыва');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameColors.background,
      body: Center(
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = 1 + _pulseController.value * 0.03;
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 520),
            decoration: BoxDecoration(
              color: GameColors.background.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: GameColors.accent.withOpacity(0.25),
                  blurRadius: 24,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _GlitchTitle(),
                const SizedBox(height: 16),
                Text(
                  'Best Score: $_bestScore',
                  style: GoogleFonts.rajdhani(
                    fontSize: 20,
                    color: GameColors.accent,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Difficulty',
                  style: GoogleFonts.rajdhani(
                    fontSize: 18,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: [
                    _DifficultyChip(
                      label: 'Easy',
                      selected: _difficulty == GameDifficulty.easy,
                      onTap: () => _selectDifficulty(GameDifficulty.easy),
                    ),
                    _DifficultyChip(
                      label: 'Normal',
                      selected: _difficulty == GameDifficulty.normal,
                      onTap: () => _selectDifficulty(GameDifficulty.normal),
                    ),
                    _DifficultyChip(
                      label: 'Hard',
                      selected: _difficulty == GameDifficulty.hard,
                      onTap: () => _selectDifficulty(GameDifficulty.hard),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.volume_up, color: Colors.white70),
                    Switch(
                      value: _soundEnabled,
                      activeThumbColor: GameColors.accent,
                      onChanged: (value) async {
                        setState(() => _soundEnabled = value);
                        AudioService.instance.setEnabled(value);
                        await StorageService.instance.setSoundEnabled(value);
                      },
                    ),
                    Text(
                      _soundEnabled ? 'Sound On' : 'Sound Off',
                      style: GoogleFonts.rajdhani(color: Colors.white70),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GameColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _startGame,
                  child: Text(
                    'START GAME',
                    style: GoogleFonts.orbitron(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _checkForUpdates,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: GameColors.accent.withOpacity(0.6)),
                    foregroundColor: Colors.white70,
                  ),
                  child: Text(
                    'ПРОВЕРИТЬ ОБНОВЛЕНИЯ',
                    style: GoogleFonts.rajdhani(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _requestReview,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: GameColors.accent.withOpacity(0.6)),
                    foregroundColor: Colors.white70,
                  ),
                  child: Text(
                    'ОСТАВИТЬ ОТЗЫВ',
                    style: GoogleFonts.rajdhani(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectDifficulty(String value) {
    setState(() => _difficulty = value);
    StorageService.instance.setLastDifficulty(value);
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? GameColors.secondary : GameColors.platform,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: GameColors.accent.withOpacity(0.4),
                blurRadius: 12,
              )
          ],
        ),
        child: Text(
          label,
          style: GoogleFonts.rajdhani(
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }
}

class _GlitchTitle extends StatefulWidget {
  const _GlitchTitle();

  @override
  State<_GlitchTitle> createState() => _GlitchTitleState();
}

class _GlitchTitleState extends State<_GlitchTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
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
        final dx = (_random.nextDouble() - 0.5) * 4;
        final dy = (_random.nextDouble() - 0.5) * 2;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(dx, dy),
              child: Text(
                'CYBER RUNNER',
                style: GoogleFonts.orbitron(
                  fontSize: 32,
                  color: GameColors.primary,
                ),
              ),
            ),
            Text(
              'CYBER RUNNER',
              style: GoogleFonts.orbitron(
                fontSize: 32,
                color: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }
}
