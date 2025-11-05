import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ancient_spike/core/settings_provider.dart';
import 'package:ancient_spike/services/audio_service.dart';

// Імпортуємо наш новий SplashScreen
import 'package:ancient_spike/features/splash/splash_screen.dart'; 

Future<void> main() async {
  // ... (весь код ініціалізації залишається без змін) ...
  
  WidgetsFlutterBinding.ensureInitialized();
  final settingsProvider = SettingsProvider();
  final audioService = AudioService();

  while (!settingsProvider.isInitialized) {
    await Future.delayed(const Duration(milliseconds: 100));
  }
  audioService.init(settingsProvider.isMuted);
  settingsProvider.addListener(() {
    audioService.setMute(settingsProvider.isMuted);
  });
  
  runApp(
    ChangeNotifierProvider.value(
      value: settingsProvider,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ancient Spike',
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false, // Вимкнемо банер "Debug"
      
      // Замінюємо заглушку на SplashScreen
      home: const SplashScreen(),
    );
  }
}