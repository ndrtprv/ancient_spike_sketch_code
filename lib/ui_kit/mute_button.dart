import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ancient_spike/core/settings_provider.dart';

class MuteButton extends StatelessWidget {
  final Color color; // Дозволяємо налаштувати колір

  const MuteButton({super.key, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    // 1. 'watch' - для перебудови віджета при зміні стану
    final isMuted = context.watch<SettingsProvider>().isMuted;

    return IconButton(
      icon: Icon(
        isMuted ? Icons.volume_off : Icons.volume_up,
        color: color,
        size: 30, // Збільшимо розмір для зручності
      ),
      onPressed: () {
        // 2. 'read' - для виклику методу без "слухання"
        context.read<SettingsProvider>().toggleMute();
      },
    );
  }
}