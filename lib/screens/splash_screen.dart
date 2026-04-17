import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
    Future.delayed(const Duration(milliseconds: 3000), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MenuScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: Stack(
        children: [
          // Animated road grid background
          const _RoadGridBackground(),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF111827),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00F5A0).withOpacity(0.4),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: const Center(
                    child: Text('🚦', style: TextStyle(fontSize: 52)),
                  ),
                )
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut)
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: 32),

                // Title
                const Text(
                  'CRASHLESS',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                    color: Color(0xFFEEF2FF),
                  ),
                )
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 8),

                const Text(
                  'TRAFFIC CONTROL CHAOS',
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 4,
                    color: Color(0xFF00F5A0),
                  ),
                )
                    .animate(delay: 400.ms)
                    .fadeIn(duration: 500.ms),

                const SizedBox(height: 60),

                // Loading dots
                _LoadingDots().animate(delay: 800.ms).fadeIn(),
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
      builder: (_, __) => CustomPaint(
        size: MediaQuery.of(context).size,
        painter: _GridPainter(_ctrl.value),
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
      ..color = const Color(0xFF1A2235)
      ..strokeWidth = 1;

    // Moving vertical lines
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

    // Moving car dots
    final dotPaint = Paint()..color = const Color(0xFF00F5A0).withOpacity(0.5);
    for (int i = 0; i < 8; i++) {
      final fx = (i * 120.0 + t * 200) % size.width;
      final fy = (i * 67.0) % size.height;
      canvas.drawCircle(Offset(fx, fy), 2, dotPaint);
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
          final opacity = v < 0.5 ? v * 2 : (1 - v) * 2;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00F5A0).withOpacity(opacity),
            ),
          );
        }),
      ),
    );
  }
}
