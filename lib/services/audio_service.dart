import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgPlayer = AudioPlayer();
  bool _musicEnabled = true;
  bool _initialized = false;

  static const String _musicKey = 'crashlessx_music_enabled';

  bool get musicEnabled => _musicEnabled;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();
    _musicEnabled = prefs.getBool(_musicKey) ?? true;
    await _bgPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgPlayer.setVolume(0.4);
  }

  Future<void> playBgMusic() async {
    if (!_musicEnabled) return;
    try {
      await _bgPlayer.play(AssetSource('music.mp3'));
    } catch (_) {
      // No audio file yet — silently ignore
    }
  }

  Future<void> pauseBgMusic() async {
    await _bgPlayer.pause();
  }

  Future<void> resumeBgMusic() async {
    if (!_musicEnabled) return;
    try {
      await _bgPlayer.resume();
    } catch (_) {}
  }

  Future<void> stopBgMusic() async {
    await _bgPlayer.stop();
  }

  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, enabled);
    if (enabled) {
      await resumeBgMusic();
    } else {
      await pauseBgMusic();
    }
  }

  Future<void> dispose() async {
    await _bgPlayer.dispose();
  }
}