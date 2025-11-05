import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ancient_spike/core/settings_provider.dart';
import 'package:ancient_spike/features/game/game_screen.dart';
import 'package:ancient_spike/ui_kit/partner_offer_dialog.dart';
import 'package:ancient_spike/ui_kit/mute_button.dart';

// Використовуємо ту саму мапу, що й у GameScreen
const Map<int, int> levelDurations = {
  1: 15,
  2: 30,
  3: 45,
  4: 60,
  5: 120,
};

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  bool _isOnScreen = true;

  @override
  void initState() {
    super.initState();
    _isOnScreen = true;
    
    // Запускаємо таймер для показу PartnerOffer
    // TODO: Додати перевірку налаштувань
    _showOfferDialog(const Duration(seconds: 4));
  }

  void _showOfferDialog(Duration delay) {
    Timer(delay, () {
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
    _isOnScreen = false;
    super.dispose();
  }

  void _navigateToGame(int level) {
    _isOnScreen = false; // Позначаємо перед навігацією
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(level: level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Level'),
        actions: const [
          MuteButton(color: Colors.white), // 2. Додано
          SizedBox(width: 10),
        ],
      ),
      body: ListView.builder(
        itemCount: levelDurations.length,
        itemBuilder: (context, index) {
          int level = index + 1;
          int duration = levelDurations[level]!;
          // Отримуємо найкращий рахунок з провайдера
          int bestScore = settings.getBestScore(level);

          return Card(
            margin: const EdgeInsets.all(12.0),
            child: ListTile(
              title: Text('Level $level', style: const TextStyle(fontSize: 20)),
              subtitle: Text(
                'Duration: ${duration}s\nBest Score: $bestScore',
              ),
              trailing: const Icon(Icons.play_arrow_rounded, size: 40),
              onTap: () => _navigateToGame(level),
            ),
          );
        },
      ),
    );
  }
}