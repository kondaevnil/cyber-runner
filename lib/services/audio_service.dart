import 'package:audioplayers/audioplayers.dart';

class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _bgmPlayer = AudioPlayer();
  bool _enabled = true;

  Future<void> init() async {
    final bgmContext = AudioContext(
      android: AudioContextAndroid(
        usageType: AndroidUsageType.game,
        contentType: AndroidContentType.music,
        audioFocus: AndroidAudioFocus.none,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: {AVAudioSessionOptions.mixWithOthers},
      ),
    );
    final sfxContext = AudioContext(
      android: AudioContextAndroid(
        usageType: AndroidUsageType.game,
        contentType: AndroidContentType.sonification,
        audioFocus: AndroidAudioFocus.none,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: {AVAudioSessionOptions.mixWithOthers},
      ),
    );

    await _bgmPlayer.setAudioContext(bgmContext);
    await _sfxPlayer.setAudioContext(sfxContext);
  }

  void setEnabled(bool enabled) {
    _enabled = enabled;
    if (!enabled) {
      _bgmPlayer.stop();
    }
  }

  Future<void> playBackground() async {
    if (!_enabled) return;
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(0.25);
    await _bgmPlayer.play(AssetSource('audio/background_music.mp3'));
  }

  Future<void> stopBackground() async {
    await _bgmPlayer.stop();
  }

  Future<void> playJump() async => _playSfx('audio/jump.wav');
  Future<void> playDoubleJump() async => _playSfx('audio/jump.wav');
  Future<void> playCollision() async => _playSfx('audio/collision.wav');
      Future<void> playScoreMilestone() async =>
        _playSfx('audio/score_milestone.wav', volume: 0.2);

  Future<void> _playSfx(String asset, {double? volume}) async {
    if (!_enabled) return;
    if (volume != null) {
      await _sfxPlayer.setVolume(volume);
    }
    await _sfxPlayer.play(AssetSource(asset));
  }
}
