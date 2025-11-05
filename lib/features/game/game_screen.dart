import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ancient_spike/services/audio_service.dart';
import 'package:ancient_spike/features/game_over/game_over_screen.dart';
import 'package:ancient_spike/ui_kit/mute_button.dart';

// --- Конфігурація гри (без змін) ---
const Map<int, int> levelDurations = { 1: 15, 2: 30, 3: 45, 4: 60, 5: 120 };
const Map<int, double> levelSpeeds = { 1: 150.0, 2: 180.0, 3: 220.0, 4: 260.0, 5: 300.0 };
const double _gravity = 25.0;
const double _jumpForce = -8.0;
const double _scarabSize = 50.0;
const double _spikeMinWidth = 40.0;
const double _spikeMaxWidth = 80.0;
const double _spikeMinHeight = 80.0;
const double _spikeMaxHeight = 200.0;
const double _spikeInterval = 1.5;

class _Spike {
  Rect rect;
  _Spike({required this.rect});
}

class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _controller;
  late Timer _levelTimer;
  Timer? _spikeTimer;

  int _timeRemaining = 0;
  bool _isPaused = false;
  late double _levelSpeed;

  double _scarabY = 0;
  double _velocity = 0;

  Size? _screenSize;
  Rect get _scarabRect => Rect.fromLTWH(
      (_screenSize?.width ?? 0) * 0.4, 
      _scarabY,
      _scarabSize,
      _scarabSize);

  final List<_Spike> _spikes = [];
  final Random _random = Random();

  bool _isGameInitialized = false;

  @override
  void initState() {
    super.initState();
    _timeRemaining = levelDurations[widget.level] ?? 15;
    _levelSpeed = levelSpeeds[widget.level] ?? 150.0;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_gameLoop);
    
    _startLevelTimer();
    AudioService().playGameMusic();
    
    // --- 1. ВИРІШЕННЯ: Запускаємо логіку ПІСЛЯ першого кадру ---
    // Це гарантує, що build() та LayoutBuilder вже відпрацювали
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGameLogic();
    });
  }

  void _startGameLogic() {
    // 2. Додаємо захист: запускаємо лише один раз
    //    і тільки якщо _screenSize вже встановлено (LayoutBuilder'ом)
    if (_isGameInitialized || _screenSize == null) return; 
    
    _scarabY = _screenSize!.height / 2 - (_scarabSize / 2);

    _spikeTimer = Timer.periodic(Duration(milliseconds: (_spikeInterval * 1000).toInt()), (timer) {
      if (!_isPaused) {
        _spawnSpike();
      }
    });

    _controller.repeat();

    // --- 3. Цей setState тепер БЕЗПЕЧНИЙ ---
    // (оскільки він викликається у callback, а не під час build)
    setState(() {
      _isGameInitialized = true;
    });
  }

  void _startLevelTimer() {
    // ... (без змін)
    _levelTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;
      if (_timeRemaining > 0) {
        setState(() { _timeRemaining--; });
      } else {
        _finishGame(true);
      }
    });
  }

  void _gameLoop() {
    if (!_isGameInitialized || _isPaused || !mounted || _controller.lastElapsedDuration == null || _screenSize == null) {
      return;
    }
    // ... (решта логіки _gameLoop без змін) ...
    final double deltaTime = _controller.lastElapsedDuration!.inMilliseconds / 1000.0;
    _velocity += _gravity * deltaTime * 60;
    _scarabY += _velocity * deltaTime * 60;
    _updateSpikes(deltaTime);

    if (_checkCollisions()) {
      AudioService().playSfx('hit.mp3');
      _finishGame(false);
      return;
    }
    if (_scarabY > _screenSize!.height - _scarabSize || _scarabY < 0) {
      AudioService().playSfx('hit.mp3');
      _finishGame(false);
      return;
    }
    setState(() {});
  }
  
  // ... (решта коду: _spawnSpike, _updateSpikes, _checkCollisions, _jump, _togglePause, dispose, _finishGame - без змін) ...
  
  void _spawnSpike() {
    if (_screenSize == null) return;
    final double width = _random.nextDouble() * (_spikeMaxWidth - _spikeMinWidth) + _spikeMinWidth;
    final double height = _random.nextDouble() * (_spikeMaxHeight - _spikeMinHeight) + _spikeMinHeight;
    final double yPos = _screenSize!.height - height; 
    final Rect rect = Rect.fromLTWH(_screenSize!.width, yPos, width, height);
    _spikes.add(_Spike(rect: rect));
  }
  
  void _updateSpikes(double deltaTime) {
    for (int i = 0; i < _spikes.length; i++) {
      _spikes[i].rect = _spikes[i].rect.translate(-_levelSpeed * deltaTime, 0);
    }
    _spikes.removeWhere((spike) => spike.rect.right < 0);
  }

  bool _checkCollisions() {
    if (_screenSize == null) return false;
    for (final spike in _spikes) {
      if (_scarabRect.overlaps(spike.rect)) {
        return true;
      }
    }
    return false;
  }
  
  void _jump() {
    if (_isPaused || !_isGameInitialized) return;
    setState(() { _velocity = _jumpForce; });
  }

  void _togglePause() {
    if (!_isGameInitialized) return;
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) { _controller.stop(); } else { _controller.repeat(); }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_gameLoop);
    _controller.dispose();
    _levelTimer.cancel();
    _spikeTimer?.cancel(); 
    AudioService().stopMusic();
    super.dispose();
  }

  void _finishGame(bool didWin) {
    if (!mounted) return;
    _controller.stop();
    _levelTimer.cancel();
    _spikeTimer?.cancel(); 
    if (!didWin) {
      AudioService().playSfx('game_over.mp3');
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameOverScreen(
          didWin: didWin,
          score: _timeRemaining,
          level: widget.level,
        ),
      ),
    );
  }

  // --- 4. ОНОВЛЕНИЙ МЕТОД BUILD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            
            // --- 5. Ми тепер ТІЛЬКИ зберігаємо розмір ---
            // (БЕЗ виклику _startGameLogic)
            _screenSize = constraints.biggest;

            // --- 6. Ми показуємо завантаження або гру ---
            //    залежно від прапора _isGameInitialized
            if (!_isGameInitialized) {
              // _startGameLogic() у initState викличе setState
              // і перебудує цей віджет, прибравши індикатор
              return const Center(child: CircularProgressIndicator());
            }

            // Гра ініціалізована, показуємо UI
            return GestureDetector(
              onTap: _jump,
              child: Container(
                width: _screenSize!.width,
                height: _screenSize!.height,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/background.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Скарабей
                    Positioned(
                      top: _scarabY,
                      left: _scarabRect.left,
                      child: Image.asset(
                        'assets/gifs/scarab.gif',
                        width: _scarabSize,
                        height: _scarabSize,
                        fit: BoxFit.contain,
                      ),
                    ),
                    // Шипи
                    ..._spikes.map((spike) => Positioned.fromRect(
                          rect: spike.rect,
                          child: Image.asset(
                            'assets/images/spike.png',
                            fit: BoxFit.fill,
                          ),
                        )),
                    // HUD
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Time: $_timeRemaining',
                              style: const TextStyle(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [Shadow(blurRadius: 2.0)],
                              ),
                            ),
                            const MuteButton(),
                            IconButton(
                              icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause, size: 36),
                              color: Colors.white,
                              onPressed: _togglePause,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Пауза
                    if (_isPaused)
                      Container(
                        color: Colors.black.withOpacity(0.5),
                        alignment: Alignment.center,
                        child: const Text(
                          'PAUSED',
                          style: TextStyle(fontSize: 48, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}