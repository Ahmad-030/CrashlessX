import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import '../services/audio_service.dart';
import 'menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initAndNavigate();
  }

  Future<void> _initAndNavigate() async {
    await AudioService().init();
    await AudioService().playBgMusic();
    await Future.delayed(const Duration(milliseconds: 3200));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MenuScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 700),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: Stack(
        children: [
          // Splash background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // Dark gradient overlay
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xCC060B14),
                    Color(0x88060B14),
                    Color(0xDD060B14),
                  ],
                ),
              ),
            ),
          ),
          // Animated grid
          const _RoadGridBackground(),
          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Lottie or fallback
                SizedBox(
                  width: 130,
                  height: 130,
                  child: Lottie.asset(
                    'assets/lottie/light.json',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF111827),
                        border: Border.all(
                          color: const Color(0xFF00F5A0),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00F5A0).withOpacity(0.3),
                            blurRadius: 25,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('🚦', style: TextStyle(fontSize: 46)),
                      ),
                    ),
                  ),
                ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 28),
                // Gradient title
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFEEF2FF), Color(0xFF00F5A0)],
                  ).createShader(bounds),
                  child: const Text(
                    'CrashlessX',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 10,
                      color: Colors.white,
                    ),
                  ),
                )
                    .animate(delay: 250.ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color(0xFF00F5A0).withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'TRAFFIC CONTROL CHAOS',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 4,
                      color: Color(0xFF00F5A0),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).animate(delay: 450.ms).fadeIn(duration: 500.ms),
                const SizedBox(height: 60),
                _LoadingDots().animate(delay: 900.ms).fadeIn(),
                const SizedBox(height: 16),
                const Text(
                  'Loading...',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF4A5568),
                    letterSpacing: 2,
                  ),
                ).animate(delay: 1000.ms).fadeIn(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadGridBackground extends StatefulWidget {
  const _RoadGridBackground();

  @override
  State<_RoadGridBackground> createState() => _RoadGridBackgroundState();
}

class _RoadGridBackgroundState extends State<_RoadGridBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: 0.12,
        child: CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _GridPainter(_ctrl.value),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final double t;
  _GridPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF00F5A0)
      ..strokeWidth = 0.5;
    const spacing = 50.0;
    final offset = (t * spacing) % spacing;
    double x = -spacing + offset;
    while (x < size.width + spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
      x += spacing;
    }
    double y = -spacing + offset;
    while (y < size.height + spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
      y += spacing;
    }
    final dotPaint = Paint()..color = const Color(0xFF00F5A0).withOpacity(0.7);
    for (int i = 0; i < 8; i++) {
      final fx = (i * 120.0 + t * 200) % size.width;
      final fy = (i * 67.0) % size.height;
      canvas.drawCircle(Offset(fx, fy), 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => true;
}

class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: 1200.ms)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final delay = i * 0.33;
          final v = (((_ctrl.value - delay) % 1.0 + 1.0) % 1.0);
          final opacity = (v < 0.5 ? v * 2 : (1 - v) * 2).clamp(0.1, 1.0);
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00F5A0).withOpacity(opacity),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00F5A0).withOpacity(opacity * 0.5),
                  blurRadius: 6,
                )
              ],
            ),
          );
        }),
      ),
    );
  }
}