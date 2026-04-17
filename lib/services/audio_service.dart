import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/widgets.dart';

/// Singleton audio service with background lifecycle support.
/// Music automatically pauses when the app goes to the background
/// and resumes (if enabled) when the app returns to the foreground.
class AudioService with WidgetsBindingObserver {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgPlayer = AudioPlayer();
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _isPlaying = false;
  bool _observerRegistered = false;

  static const String _musicKey = 'crashlessx_music_enabled';

  bool get musicEnabled => _musicEnabled;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    final prefs = await SharedPreferences.getInstance();
    _musicEnabled = prefs.getBool(_musicKey) ?? true;
    await _bgPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgPlayer.setVolume(0.4);

    // Register lifecycle observer to pause/resume music in background
    if (!_observerRegistered) {
      WidgetsBinding.instance.addObserver(this);
      _observerRegistered = true;
    }
  }

  /// Called automatically by Flutter when app lifecycle changes.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      // App went to background — stop music immediately
        _bgPlayer.pause();
        break;
      case AppLifecycleState.resumed:
      // App returned to foreground — resume if music was playing and enabled
        if (_musicEnabled && _isPlaying) {
          _bgPlayer.resume();
        }
        break;
      case AppLifecycleState.inactive:
      // Transitional state — do nothing
        break;
    }
  }

  Future<void> playBgMusic() async {
    if (!_musicEnabled) return;
    try {
      _isPlaying = true;
      await _bgPlayer.play(AssetSource('music.mp3'));
    } catch (_) {
      // No audio file yet — silently ignore
      _isPlaying = false;
    }
  }

  Future<void> pauseBgMusic() async {
    await _bgPlayer.pause();
    // Note: don't set _isPlaying = false here — game screens call this
    // temporarily and we restore on return.
  }

  Future<void> resumeBgMusic() async {
    if (!_musicEnabled) return;
    try {
      _isPlaying = true;
      await _bgPlayer.resume();
    } catch (_) {}
  }

  Future<void> stopBgMusic() async {
    _isPlaying = false;
    await _bgPlayer.stop();
  }

  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, enabled);
    if (enabled) {
      _isPlaying = true;
      await resumeBgMusic();
    } else {
      await _bgPlayer.pause();
    }
  }

  Future<void> disposeService() async {
    if (_observerRegistered) {
      WidgetsBinding.instance.removeObserver(this);
      _observerRegistered = false;
    }
    await _bgPlayer.dispose();
  }
}