import 'package:audioplayers/audioplayers.dart';

class AudioService {
  // Singleton pattern
  AudioService._privateConstructor();
  static final AudioService _instance = AudioService._privateConstructor();
  factory AudioService() {
    return _instance;
  }

  // Players
  // Background music player
  final AudioPlayer _musicPlayer = AudioPlayer();
  // SFX player
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _isMuted = false;
  String? _currentMusicPath; // Track path

  // Initialization
  void init(bool isMuted) {
    _isMuted = isMuted;
    _musicPlayer.setVolume(_isMuted ? 0 : 1);
    _sfxPlayer.setVolume(_isMuted ? 0 : 1);

    // Set the player 
    _musicPlayer.setReleaseMode(ReleaseMode.loop);
  }

  // Music management
  // Plays in the menu or during level selection
  Future<void> playMenuMusic() async {
    const path = 'audio/menu.mp3';
    // If the music is playing, we don't reload
    if (_currentMusicPath == path) return; 

    await _musicPlayer.stop();
    await _musicPlayer.play(AssetSource(path));
    _currentMusicPath = path;
  }

  // Used during the game
  Future<void> playGameMusic() async {
    const path = 'audio/background.mp3';
    if (_currentMusicPath == path) return;

    await _musicPlayer.stop();
    await _musicPlayer.play(AssetSource(path));
    _currentMusicPath = path;
  }

  Future<void> stopMusic() async {
    await _musicPlayer.stop();
    _currentMusicPath = null;
  }

  // SFX play
  Future<void> playSfx(String fileName) async {
    if (_isMuted) return;
    // Use `play` from 'assets' for SFX
    await _sfxPlayer.play(AssetSource('audio/$fileName'));
  }

  // Volume regulation
  void setMute(bool mute) {
    _isMuted = mute;
    _musicPlayer.setVolume(_isMuted ? 0 : 1);
    _sfxPlayer.setVolume(_isMuted ? 0 : 1);
  }

  // Resource disposal
  void dispose() {
    _musicPlayer.dispose();
    _sfxPlayer.dispose();
  }
}