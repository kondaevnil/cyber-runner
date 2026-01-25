import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const _keyBestScore = 'bestScore';
  static const _keyLastDifficulty = 'lastDifficulty';
  static const _keyGamesPlayed = 'gamesPlayed';
  static const _keyTotalScore = 'totalScore';
  static const _keySoundEnabled = 'soundEnabled';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int get bestScore => _prefs.getInt(_keyBestScore) ?? 0;
  String get lastDifficulty => _prefs.getString(_keyLastDifficulty) ?? 'normal';
  int get gamesPlayed => _prefs.getInt(_keyGamesPlayed) ?? 0;
  int get totalScore => _prefs.getInt(_keyTotalScore) ?? 0;
  bool get soundEnabled => _prefs.getBool(_keySoundEnabled) ?? true;

  Future<void> setBestScore(int value) => _prefs.setInt(_keyBestScore, value);
  Future<void> setLastDifficulty(String value) =>
      _prefs.setString(_keyLastDifficulty, value);
  Future<void> setGamesPlayed(int value) => _prefs.setInt(_keyGamesPlayed, value);
  Future<void> setTotalScore(int value) => _prefs.setInt(_keyTotalScore, value);
  Future<void> setSoundEnabled(bool value) =>
      _prefs.setBool(_keySoundEnabled, value);
}
