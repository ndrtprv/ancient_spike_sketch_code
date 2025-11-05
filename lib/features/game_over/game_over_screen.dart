import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ancient_spike/core/settings_provider.dart';
import 'package:ancient_spike/services/audio_service.dart';
import 'package:ancient_spike/features/main_menu/main_menu_screen.dart';
import 'package:ancient_spike/features/game/game_screen.dart'; // Для кнопки Replay
import 'package:ancient_spike/ui_kit/partner_offer_dialog.dart';

class GameOverScreen extends StatefulWidget {
  final bool didWin;
  final int score;
  final int level;

  const GameOverScreen({
    super.key,
    required this.didWin,
    required this.score,
    required this.level,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  // Прапор для безпечного показу діалогу
  bool _isOnScreen = true;

  @override
  void initState() {
    super.initState();
    _isOnScreen = true;

    if (widget.didWin) {
      // 1. Відтворюємо звук перемоги
      AudioService().playSfx('win.wav');

      // 2. Зберігаємо найкращий рахунок
      // Використовуємо context.read() в initState
      final settings = context.read<SettingsProvider>();
      settings.updateBestScore(widget.level, widget.score);
      
    } else {
      // Звук 'game_over.mp3' вже відтворено в GameScreen
    }

    // 3. Запускаємо таймер для показу PartnerOffer
    // TODO: Додати перевірку налаштувань з SettingsProvider
    _showOfferDialog(const Duration(seconds: 2));
  }

  void _showOfferDialog(Duration delay) {
    Timer(delay, () {
      // ВАЖЛИВО: Перевіряємо, чи ми ще на цьому екрані
      if (mounted && _isOnScreen) {
        showDialog(
          context: context,
          builder: (context) => const PartnerOfferDialog(),
        );
      }
    });
  }

  @override
  void dispose() {
    _isOnScreen = false; // Позначаємо, що екран більше не активний
    super.dispose();
  }

  void _backToMenu() {
    _isOnScreen = false; // Позначаємо перед навігацією
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainMenuScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _replayLevel() {
    _isOnScreen = false; // Позначаємо перед навігацією
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (context) => GameScreen(level: widget.level)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.didWin ? 'Level ${widget.level} Complete!' : 'Game Over';
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 4. Анімація перемоги
            if (widget.didWin)
              Image.asset('assets/gifs/win.gif', height: 200),
            
            Text(title,
                style: const TextStyle(fontSize: 32, color: Colors.white)),
            Text('Your Score: ${widget.score}',
                style: const TextStyle(fontSize: 24, color: Colors.amber)),
            const SizedBox(height: 40),
            
            // Кнопка Replay
            ElevatedButton(
              onPressed: _replayLevel,
              child: const Text('Replay Level'),
            ),
            const SizedBox(height: 20),
            
            // Кнопка Main Menu
            ElevatedButton(
              onPressed: _backToMenu,
              child: const Text('Main Menu'),
            ),
          ],
        ),
      ),
    );
  }
}