import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_state.dart';
import '../models/obstacle.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../widgets/background.dart';
import '../widgets/obstacle_widget.dart';
import '../widgets/player.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.initialDifficulty});

  final String initialDifficulty;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
  with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static int _sessionBestScore = 0;

  final GameState _gameState = GameState();
  final List<Obstacle> _obstacles = [];
  final Random _random = Random();
  final BackgroundPainter _background = BackgroundPainter();
  final ObstacleWidget _obstacleWidget = ObstacleWidget();

  late Player _player;
  late Ticker _ticker;
  Duration _lastTick = Duration.zero;
  double _spawnTimer = 0;
  double _spawnInterval = 2.0;
  double _scoreAccumulator = 0;
  double _recordBannerTimer = 0;
  int _nextLevelScore = 0;
  double _fpsAccumulator = 0;
  int _fpsFrames = 0;
  int _fps = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _gameState.difficulty = widget.initialDifficulty;
    _applyDifficulty();
    _player = Player(x: 0, y: 0);
    _ticker = createTicker(_onTick);
    _gameState.isPlaying = true;
    _nextLevelScore = _levelScoreStep(_gameState.level);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _ticker.start();
        AudioService.instance.playBackground();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    AudioService.instance.stopBackground();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      AudioService.instance.stopBackground();
    }
    if (state == AppLifecycleState.resumed && _gameState.isPlaying) {
      AudioService.instance.playBackground();
    }
  }

  void _applyDifficulty() {
    switch (_gameState.difficulty) {
      case GameDifficulty.easy:
        _gameState.gameSpeed = 2.5;
        _spawnInterval = 3.0;
        break;
      case GameDifficulty.hard:
        _gameState.gameSpeed = 4.0;
        _spawnInterval = 1.6;
        break;
      default:
        _gameState.gameSpeed = 3.0;
        _spawnInterval = 2.2;
    }
  }

  void _onTick(Duration elapsed) {
    final delta = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (!_gameState.isPlaying) return;

    final size = MediaQuery.of(context).size;
    final groundY = size.height * 0.82 - GamePhysics.playerHeight;
    if (_player.y == 0) {
      _player = Player(x: size.width * 0.2, y: groundY);
    }

    _player.update(delta, groundY);
    _background.update(delta, _gameState.gameSpeed, size.width);

    for (final obstacle in _obstacles) {
      obstacle.x -= _gameState.gameSpeed * delta * 60;
      if (obstacle.type == ObstacleType.flying) {
        obstacle.rotation += delta * 4;
      }
    }

    _spawnTimer += delta;
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnInterval = _nextSpawnInterval();
      _spawnObstacle(size, groundY);
    }

    _obstacles.removeWhere((obstacle) => obstacle.x + obstacle.width < -20);

    if (_checkCollision()) {
      _gameOver();
      return;
    }

    _scoreAccumulator += delta * 60;
    while (_scoreAccumulator >= 1) {
      _scoreAccumulator -= 1;
      _gameState.score += 1;
      if (_gameState.score > _sessionBestScore) {
        _sessionBestScore = _gameState.score;
        _recordBannerTimer = 2.5;
      }
      if (_gameState.score >= _nextLevelScore) {
        _gameState.level += 1;
        _gameState.gameSpeed += GameRules.speedIncrease;
        _nextLevelScore += _levelScoreStep(_gameState.level);
        AudioService.instance.playScoreMilestone();
      }
    }

    if (_recordBannerTimer > 0) {
      _recordBannerTimer -= delta;
      if (_recordBannerTimer < 0) {
        _recordBannerTimer = 0;
      }
    }

    _fpsFrames += 1;
    _fpsAccumulator += delta;
    if (_fpsAccumulator >= 1) {
      _fps = _fpsFrames;
      _fpsFrames = 0;
      _fpsAccumulator = 0;
    }

    setState(() {});
  }

  bool _checkCollision() {
    final playerBox = _player.hitbox;
    for (final obstacle in _obstacles) {
      final box = Rect.fromLTWH(obstacle.x, obstacle.y, obstacle.width, obstacle.height);
      if (playerBox.overlaps(box)) {
        return true;
      }
    }
    return false;
  }

  double _nextSpawnInterval() {
    switch (_gameState.difficulty) {
      case GameDifficulty.easy:
        return 2.5 + _random.nextDouble() * 1.5;
      case GameDifficulty.hard:
        return 1.0 + _random.nextDouble() * 1.5;
      default:
        return 1.5 + _random.nextDouble() * 1.5;
    }
  }

  void _spawnObstacle(Size size, double groundY) {
    final canSpawnHigh = _gameState.difficulty != GameDifficulty.easy || _gameState.score > 200;
    final typeRoll = _random.nextDouble();
    ObstacleType type = ObstacleType.low;
    if (typeRoll > 0.7 && canSpawnHigh) {
      type = ObstacleType.high;
    } else if (typeRoll > 0.5) {
      type = ObstacleType.flying;
    }

    double height = 40;
    if (type == ObstacleType.high) height = 80;
    if (type == ObstacleType.flying) height = 30;

    final width = 30 + _random.nextDouble() * 20;
    final y = type == ObstacleType.flying
        ? groundY - 90 - _random.nextDouble() * 40
        : groundY + GamePhysics.playerHeight - height;

    _obstacles.add(
      Obstacle(
        type: type,
        x: size.width + 40,
        y: y,
        width: width,
        height: height,
      ),
    );
  }

  void _onTap() {
    if (_gameState.isGameOver) return;
    final unlocked = _gameState.score >= GameRules.scoreToUnlockDoubleJump;
    final jumpType = _player.jump(doubleJumpUnlocked: unlocked);
    if (jumpType == JumpType.single) {
      AudioService.instance.playJump();
    } else if (jumpType == JumpType.doubleJump) {
      AudioService.instance.playDoubleJump();
    }
  }

  Future<void> _gameOver() async {
    _gameState.isPlaying = false;
    _gameState.isGameOver = true;
    await AudioService.instance.stopBackground();
    AudioService.instance.playCollision();
    final storage = StorageService.instance;
    _gameState.gamesPlayed = storage.gamesPlayed + 1;
    _gameState.totalScore = storage.totalScore + _gameState.score;
    if (_gameState.score > storage.bestScore) {
      _gameState.bestScore = _gameState.score;
      await storage.setBestScore(_gameState.score);
    } else {
      _gameState.bestScore = storage.bestScore;
    }
    await storage.setGamesPlayed(_gameState.gamesPlayed);
    await storage.setTotalScore(_gameState.totalScore);
    setState(() {});
  }

  void _resetGame() {
    _obstacles.clear();
    _gameState.score = 0;
    _gameState.level = 1;
    _gameState.isGameOver = false;
    _gameState.isPlaying = true;
    _recordBannerTimer = 0;
    _applyDifficulty();
    _scoreAccumulator = 0;
    _nextLevelScore = _levelScoreStep(_gameState.level);
    AudioService.instance.playBackground();
  }

  int _levelScoreStep(int level) {
    final base = 60;
    final quadratic = level * level * 8;
    final linear = level * 12;
    return base + quadratic + linear;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameColors.background,
      body: RawKeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKey: (event) {
          if (event is RawKeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
            _onTap();
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onTap,
          child: Stack(
            children: [
              CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _GamePainter(
                  background: _background,
                  player: _player,
                  obstacles: _obstacles,
                  obstacleWidget: _obstacleWidget,
                ),
              ),
              Positioned(
                top: 40,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HudChip(label: 'Score: ${_gameState.score}'),
                    _HudChip(label: 'Current Difficulty: ${_gameState.level}'),
                  ],
                ),
              ),
              Positioned(
                top: 80,
                right: 20,
                child: _HudChip(label: 'FPS: $_fps'),
              ),
              if (_gameState.score >= GameRules.scoreToUnlockDoubleJump)
                Positioned(
                  top: 120,
                  left: 20,
                  child: Text(
                    'Double Jump Unlocked',
                    style: GoogleFonts.rajdhani(
                      color: GameColors.accent,
                      fontSize: 16,
                    ),
                  ),
                ),
              if (_recordBannerTimer > 0)
                Positioned(
                  top: 160,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: GameColors.primary.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'NEW RECORD! $_sessionBestScore',
                      style: GoogleFonts.orbitron(fontSize: 14, color: Colors.white),
                    ),
                  ),
                ),
              if (_gameState.isGameOver)
                Center(
                  child: GameOverScreen(
                    score: _gameState.score,
                    bestScore: _gameState.bestScore,
                    level: _gameState.level,
                    onRetry: _resetGame,
                    onMenu: () => Navigator.of(context).pop(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: GameColors.platform.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: GameColors.accent.withOpacity(0.2),
            blurRadius: 8,
          )
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.rajdhani(
          fontSize: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _GamePainter extends CustomPainter {
  _GamePainter({
    required this.background,
    required this.player,
    required this.obstacles,
    required this.obstacleWidget,
  });

  final BackgroundPainter background;
  final Player player;
  final List<Obstacle> obstacles;
  final ObstacleWidget obstacleWidget;

  @override
  void paint(Canvas canvas, Size size) {
    background.paint(canvas, size);
    for (final obstacle in obstacles) {
      obstacleWidget.paint(canvas, obstacle);
    }
    player.paint(canvas, Paint());

    final landingPoints = player.landingSquash();
    if (landingPoints.isNotEmpty) {
      final paint = Paint()..color = GameColors.accent.withOpacity(0.4);
      for (final point in landingPoints) {
        canvas.drawCircle(point, 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
