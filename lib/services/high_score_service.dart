import 'package:shared_preferences/shared_preferences.dart';

class HighScoreService {
  static const String _highScoreKey = 'crashlessx_high_score';
  static const String _totalGamesKey = 'crashlessx_total_games';

  static Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_highScoreKey) ?? 0;
  }

  static Future<bool> saveScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentHigh = prefs.getInt(_highScoreKey) ?? 0;
    final totalGames = prefs.getInt(_totalGamesKey) ?? 0;
    await prefs.setInt(_totalGamesKey, totalGames + 1);
    if (score > currentHigh) {
      await prefs.setInt(_highScoreKey, score);
      return true; // new high score
    }
    return false;
  }

  static Future<int> getTotalGames() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalGamesKey) ?? 0;
  }
}
