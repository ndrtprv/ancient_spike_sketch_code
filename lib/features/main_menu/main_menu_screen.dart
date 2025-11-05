import 'package:flutter/material.dart';
import 'package:ancient_spike/services/audio_service.dart';
import 'package:ancient_spike/features/level_selection/level_selection_screen.dart';
import 'package:ancient_spike/ui_kit/mute_button.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    AudioService().playMenuMusic();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Main Menu'),
        backgroundColor: Colors.transparent, // Робимо AppBar прозорим
        elevation: 0, // Прибираємо тінь
        actions: const [
          MuteButton(color: Colors.white),
          SizedBox(width: 10),
        ],
      ),
      // 1. Огортаємо Scaffold у Container
      body: Container(
        // 2. Встановлюємо фон
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background-second.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: ElevatedButton(
            child: const Text('Play'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LevelSelectionScreen(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}