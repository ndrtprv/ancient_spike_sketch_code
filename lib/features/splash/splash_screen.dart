import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ancient_spike/features/main_menu/main_menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  void _navigateToHome() {
    // Імітуємо завантаження
    Timer(const Duration(seconds: 3), () {
      if (mounted) { // Перевіряємо, чи віджет ще існує
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainMenuScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        // TODO: Замінити на анімований GIF скарабея 
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Ancient Spike', style: TextStyle(fontSize: 24)),
          ],
        ),
      ),
    );
  }
}