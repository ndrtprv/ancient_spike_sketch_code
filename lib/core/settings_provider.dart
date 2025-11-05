import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Save data keys
const String _kMuteKey = 'is_muted';
const String _kScoresKey = 'best_scores';

class SettingsProvider with ChangeNotifier {
  late SharedPreferences _prefs;

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  // Зберігаємо рахунки як Map<levelIndex, score>
  Map<int, int> _bestScores = {};
  Map<int, int> get bestScores => _bestScores;

  // Прапор для перевірки, чи дані завантажено
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  SettingsProvider() {
    // Починаємо завантаження налаштувань одразу
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();

    // Loading "Mute" state
    _isMuted = _prefs.getBool(_kMuteKey) ?? false;

    // Loading best scores
    List<String> scoreStrings = _prefs.getStringList(_kScoresKey) ?? [];
    _bestScores = {
      for (var entry in scoreStrings)
        int.parse(entry.split(':')[0]): int.parse(entry.split(':')[1])
    };
    
    _isInitialized = true;
    
    // Notifying that initial data's loaded
    notifyListeners();
  }

  // --- Mute ---
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _prefs.setBool(_kMuteKey, _isMuted);
    notifyListeners();
    
    // Тут ми також повинні повідомити AudioService
    // Ми додамо це пізніше, коли сервіс буде підключено
  }

  // Best scores list update
  Future<void> updateBestScore(int level, int newScore) async {
    final currentBest = _bestScores[level] ?? 0;
    if (newScore > currentBest) {
      _bestScores[level] = newScore;
      
      // Конвертуємо Map у List<String> для збереження
      List<String> scoreStrings = _bestScores.entries
          .map((e) => '${e.key}:${e.value}')
          .toList();
          
      await _prefs.setStringList(_kScoresKey, scoreStrings);
      notifyListeners();
    }
  }

  // Отримуємо найкращий рахунок для певного рівня
  int getBestScore(int level) {
    return _bestScores[level] ?? 0;
  }
}