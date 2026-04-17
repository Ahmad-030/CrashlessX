import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'game_screen.dart';
import 'high_score_screen.dart';
import 'about_screen.dart';
import 'privacy_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: Stack(
        children: [
          const _AnimatedIntersectionBg(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // Logo
                  Container(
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
                  ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 20),

                  const Text(
                    'CRASHLESS',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      color: Color(0xFFEEF2FF),
                    ),
                  ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),

                  const SizedBox(height: 4),

                  const Text(
                    'TRAFFIC CONTROL CHAOS',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 3.5,
                      color: Color(0xFF00F5A0),
                    ),
                  ).animate(delay: 200.ms).fadeIn(),

                  const Spacer(flex: 2),

                  // Buttons
                  _MenuButton(
                    label: 'START GAME',
                    icon: Icons.play_arrow_rounded,
                    color: const Color(0xFF00F5A0),
                    delay: 300,
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const GameScreen(),
                        transitionsBuilder: (_, a, __, child) =>
                            FadeTransition(opacity: a, child: child),
                        transitionDuration: 400.ms,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _MenuButton(
                    label: 'HIGH SCORE',
                    icon: Icons.emoji_events_rounded,
                    color: const Color(0xFFFFD60A),
                    delay: 400,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const HighScoreScreen()),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _MenuButton(
                    label: 'ABOUT',
                    icon: Icons.info_outline_rounded,
                    color: const Color(0xFF4DA6FF),
                    delay: 500,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _MenuButton(
                    label: 'PRIVACY POLICY',
                    icon: Icons.shield_outlined,
                    color: const Color(0xFF8892A4),
                    delay: 600,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                    ),
                  ),

                  const Spacer(flex: 3),

                  Text(
                    '© 2024 Rana Production Hub',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.25),
                      letterSpacing: 1,
                    ),
                  ).animate(delay: 700.ms).fadeIn(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: 100.ms,
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.color.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.color, size: 20),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.color,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: widget.delay))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.3, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }
}

class _AnimatedIntersectionBg extends StatefulWidget {
  const _AnimatedIntersectionBg();

  @override
  State<_AnimatedIntersectionBg> createState() =>
      _AnimatedIntersectionBgState();
}

class _AnimatedIntersectionBgState extends State<_AnimatedIntersectionBg>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: 4.seconds)..repeat();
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
        opacity: 0.3,
        child: CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _BgPainter(_ctrl.value),
        ),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const roadW = 30.0;

    final roadPaint = Paint()..color = const Color(0xFF1A2235);
    canvas.drawRect(Rect.fromLTWH(cx - roadW / 2, 0, roadW, size.height), roadPaint);
    canvas.drawRect(Rect.fromLTWH(0, cy - roadW / 2, size.width, roadW), roadPaint);

    // Moving car blips
    final carPaint = Paint()..color = const Color(0xFF00F5A0);
    final pos = (t * size.height) % size.height;
    canvas.drawCircle(Offset(cx, pos), 3, carPaint);
    canvas.drawCircle(Offset(cx, (pos + size.height / 2) % size.height), 3, carPaint);

    final hPaint = Paint()..color = const Color(0xFFFF6B35);
    final hpos = (t * size.width) % size.width;
    canvas.drawCircle(Offset(hpos, cy), 3, hPaint);
    canvas.drawCircle(Offset((hpos + size.width / 2) % size.width, cy), 3, hPaint);
  }

  @override
  bool shouldRepaint(_BgPainter old) => true;
}
