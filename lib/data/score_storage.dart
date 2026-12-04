import 'package:shared_preferences/shared_preferences.dart';

class ScoreStorage {
  static const String _bestScoreKey = 'wh_quest_best_score';
  static int _memoryBestScore = 0;

  static Future<int> getBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_bestScoreKey) ?? 0;
      if (saved > _memoryBestScore) {
        _memoryBestScore = saved;
      }
    } catch (_) {
      // Gunakan _memoryBestScore jika storage browser tidak tersedia
    }
    return _memoryBestScore;
  }

  static Future<int> saveBestScore(int newScore) async {
    if (newScore > _memoryBestScore) {
      _memoryBestScore = newScore;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentBest = prefs.getInt(_bestScoreKey) ?? 0;
      if (_memoryBestScore > currentBest) {
        await prefs.setInt(_bestScoreKey, _memoryBestScore);
      }
    } catch (_) {
      // Abaikan error storage, nilai tetap tersimpan di _memoryBestScore
    }
    return _memoryBestScore;
  }
}