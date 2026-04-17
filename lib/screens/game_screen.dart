import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart' hide Direction;
import '../game/game_state.dart';
import '../game/vehicle.dart';
import '../game/intersection_painter.dart';
import '../game/game_constants.dart';
import '../services/audio_service.dart';
import '../services/high_score_service.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameState _gameState;
  late AnimationController _animCtrl;
  Timer? _renderTimer;
  double _animTick = 0;
  bool _musicOn = true;

  @override
  void initState() {
    super.initState();
    _gameState = GameState();
    _musicOn   = AudioService().musicEnabled;
    _animCtrl  = AnimationController(vsync: this, duration: 1.seconds)..repeat();
    _gameState.addListener(_onGameStateChanged);
    _gameState.startGame();
    if (_musicOn) {
      AudioService().playBgMusic(); // Or whatever your play method is called
    }
    // 30 fps repaint
    _renderTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (mounted) setState(() => _animTick += 0.033);
    });
  }

  void _onGameStateChanged() {
    if (_gameState.isGameOver && mounted) {
      Future.delayed(600.ms, () async {
        final isNew = await HighScoreService.saveScore(_gameState.score);
        if (mounted) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => GameOverScreen(
                score: _gameState.score,
                isNewHighScore: isNew,
              ),
              transitionsBuilder: (_, a, __, child) =>
                  FadeTransition(opacity: a, child: child),
              transitionDuration: 500.ms,
            ),
          );
        }
      });
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _renderTimer?.cancel();
    _animCtrl.dispose();
    _gameState.removeListener(_onGameStateChanged);
    _gameState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // ── Game canvas ──────────────────────────────────────────────────
          // Use SizedBox + explicit size on CustomPaint so the painter
          // never receives Size.zero (which caused the black screen).
          SizedBox(
            width:  size.width,
            height: size.height,
            child: CustomPaint(
              size: size,
              painter: IntersectionPainter(
                vehicles:  _gameState.vehicles,
                lights:    _gameState.lights,
                animTick:  _animTick,
              ),
            ),
          ),

          // ── HUD ──────────────────────────────────────────────────────────
          SafeArea(child: _buildHUD()),

          // ── Controls ─────────────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left:   0,
            right:  0,
            child: SafeArea(child: _buildControls()),
          ),

          // ── Ambulance warning ─────────────────────────────────────────────
          if (_gameState.hasAmbulanceWaiting)
            Positioned(
              top:   80,
              left:  0,
              right: 0,
              child: _AmbulanceWarning()
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .fadeIn(duration: 300.ms),
            ),

          // ── Pause overlay ─────────────────────────────────────────────────
          if (_gameState.isPaused) _buildPauseOverlay(),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HUD
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHUD() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Score card
          Container(
            constraints: const BoxConstraints(minWidth: 80),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color:        AppColors.surface.withOpacity(0.95),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.green.withOpacity(0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color:       AppColors.green.withOpacity(0.15),
                  blurRadius:  12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'SCORE',
                  style: TextStyle(
                    fontSize:    9,
                    color:       Color(0xFF8892A4),
                    letterSpacing: 1.5,
                    fontWeight:  FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_gameState.score}',
                  style: const TextStyle(
                    fontSize:   28,
                    fontWeight: FontWeight.w900,
                    color:      Color(0xFF00F5A0),
                    height:     1.0,
                  ),
                ),
                if (_gameState.combo >= GameConfig.comboThreshold) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color:        AppColors.yellow.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '×${_gameState.combo} COMBO',
                      style: const TextStyle(
                        fontSize:    8,
                        color:       Color(0xFFFFD60A),
                        letterSpacing: 1,
                        fontWeight:  FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Spacer(),

          // Crashes
          _HudCard(
            child: Row(
              children: List.generate(
                GameConfig.maxCrashes,
                    (i) => Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.directions_car_rounded,
                    size:  18,
                    color: i < _gameState.crashes
                        ? AppColors.red
                        : AppColors.textSecondary.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Pause button
          GestureDetector(
            onTap: _gameState.isPaused ? _gameState.resume : _gameState.pause,
            child: Container(
              width:  40,
              height: 40,
              decoration: BoxDecoration(
                color:        AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.textSecondary.withOpacity(0.3)),
              ),
              child: Icon(
                _gameState.isPaused ? Icons.play_arrow : Icons.pause,
                color: AppColors.textPrimary,
                size:  20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CONTROLS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.bg.withOpacity(0.92),
        border: Border(
          top: BorderSide(
              color: AppColors.textSecondary.withOpacity(0.15), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TrafficMeter(value: _gameState.trafficMeter),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _AxisButton(
                  label:    'N ↕ S GREEN',
                  isActive: _gameState.lights[Direction.north] ==
                      TrafficLightState.green,
                  color:    AppColors.green,
                  onTap:    _gameState.setNSGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AxisButton(
                  label:    'E ↔ W GREEN',
                  isActive: _gameState.lights[Direction.east] ==
                      TrafficLightState.green,
                  color:    AppColors.blue,
                  onTap:    _gameState.setEWGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: Direction.values
                .map((dir) => _LightToggle(
              direction: dir,
              state:     _gameState.lights[dir]!,
              onTap:     () => _gameState.toggleLight(dir),
            ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PAUSE OVERLAY
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Container(
          width:   280,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color:        AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppColors.textSecondary.withOpacity(0.2), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⏸️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize:    22,
                  fontWeight:  FontWeight.w900,
                  letterSpacing: 4,
                  color:       AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              // Music toggle
              StatefulBuilder(
                builder: (ctx, setInner) => GestureDetector(
                  onTap: () async {
                    await AudioService().setMusicEnabled(!_musicOn);
                    setInner(() => _musicOn = AudioService().musicEnabled);
                    setState(() {});
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width:    double.infinity,
                    height:   42,
                    decoration: BoxDecoration(
                      color: _musicOn
                          ? AppColors.green.withOpacity(0.1)
                          : AppColors.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _musicOn
                            ? AppColors.green.withOpacity(0.5)
                            : AppColors.textSecondary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _musicOn
                              ? Icons.music_note_rounded
                              : Icons.music_off_rounded,
                          color: _musicOn
                              ? AppColors.green
                              : AppColors.textSecondary,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _musicOn ? 'MUSIC ON' : 'MUSIC OFF',
                          style: TextStyle(
                            color: _musicOn
                                ? AppColors.green
                                : AppColors.textSecondary,
                            fontSize:    12,
                            fontWeight:  FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _PauseBtn(
                label: 'RESUME',
                color: AppColors.green,
                onTap: _gameState.resume,
              ),
              const SizedBox(height: 10),
              _PauseBtn(
                label: 'RESTART',
                color: AppColors.orange,
                onTap: () {
                  _gameState.resume();
                  _gameState.startGame();
                },
              ),
              const SizedBox(height: 10),
              _PauseBtn(
                label: 'MAIN MENU',
                color: AppColors.textSecondary,
                onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SMALL WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _HudCard extends StatelessWidget {
  final Widget child;
  const _HudCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:        AppColors.surface.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppColors.textSecondary.withOpacity(0.2), width: 1),
      ),
      child: child,
    );
  }
}

class _TrafficMeter extends StatelessWidget {
  final double value;
  const _TrafficMeter({required this.value});

  @override
  Widget build(BuildContext context) {
    final color = value > 0.7
        ? AppColors.red
        : value > 0.4
        ? AppColors.yellow
        : AppColors.green;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'TRAFFIC FLOW',
              style: TextStyle(
                  fontSize: 9,
                  color:    AppColors.textSecondary,
                  letterSpacing: 1.5),
            ),
            Text(
              value > 0.7
                  ? '⚠ JAM RISK'
                  : value > 0.4
                  ? 'BUILDING'
                  : 'CLEAR',
              style: TextStyle(fontSize: 9, color: color, letterSpacing: 1),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value:           value,
            minHeight:       6,
            backgroundColor: AppColors.cardBg,
            valueColor:      AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _AxisButton extends StatelessWidget {
  final String    label;
  final bool      isActive;
  final Color     color;
  final VoidCallback onTap;

  const _AxisButton({
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 150.ms,
        height:   44,
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.15) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? color : AppColors.textSecondary.withOpacity(0.2),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize:    11,
              fontWeight:  FontWeight.w700,
              letterSpacing: 1.5,
              color: isActive ? color : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LightToggle extends StatelessWidget {
  final Direction         direction;
  final TrafficLightState state;
  final VoidCallback      onTap;

  const _LightToggle({
    required this.direction,
    required this.state,
    required this.onTap,
  });

  String get _label {
    switch (direction) {
      case Direction.north: return 'N';
      case Direction.south: return 'S';
      case Direction.east:  return 'E';
      case Direction.west:  return 'W';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGreen = state == TrafficLightState.green;
    final color   = isGreen ? AppColors.green : AppColors.red;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 150.ms,
        width:  60,
        height: 40,
        decoration: BoxDecoration(
          color:        color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.6), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _label,
              style: TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w900,
                color:      color,
              ),
            ),
            Text(
              isGreen ? '🟢' : '🔴',
              style: const TextStyle(fontSize: 8),
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseBtn extends StatelessWidget {
  final String   label;
  final Color    color;
  final VoidCallback onTap;

  const _PauseBtn(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width:  double.infinity,
        height: 46,
        decoration: BoxDecoration(
          color:        color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color:       color,
              fontSize:    13,
              fontWeight:  FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmbulanceWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color:        AppColors.red.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🚑', style: TextStyle(fontSize: 18)),
          SizedBox(width: 8),
          Text(
            'AMBULANCE BLOCKED! CLEAR THE WAY!',
            style: TextStyle(
                fontSize:    11,
                fontWeight:  FontWeight.w700,
                color:       Colors.white,
                letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}