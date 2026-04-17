import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/high_score_service.dart';
import 'game_screen.dart';
import 'menu_screen.dart';

class GameOverScreen extends StatefulWidget {
  final int score;
  final bool isNewHighScore;

  const GameOverScreen({
    super.key,
    required this.score,
    required this.isNewHighScore,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _loadHS();
  }

  Future<void> _loadHS() async {
    final hs = await HighScoreService.getHighScore();
    if (mounted) setState(() => _highScore = hs);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Crash icon
              const Text('💥', style: TextStyle(fontSize: 72))
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.elasticOut)
                  .shake(duration: 400.ms, delay: 500.ms),

              const SizedBox(height: 16),

              const Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 6,
                  color: Color(0xFFFF3B5C),
                ),
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 8),

              const Text(
                'TOO MANY CRASHES!',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 3,
                  color: Color(0xFF8892A4),
                ),
              ).animate(delay: 300.ms).fadeIn(),

              const SizedBox(height: 40),

              // Score card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF1A2235), width: 1),
                ),
                child: Column(
                  children: [
                    _ScoreRow(
                      label: 'SCORE',
                      value: '${widget.score}',
                      color: const Color(0xFF00F5A0),
                      large: true,
                    ),
                    const SizedBox(height: 16),
                    Container(
                        height: 1,
                        color: const Color(0xFF1A2235)),
                    const SizedBox(height: 16),
                    _ScoreRow(
                      label: 'BEST',
                      value: '$_highScore',
                      color: const Color(0xFFFFD60A),
                    ),
                    if (widget.isNewHighScore) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD60A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFFFD60A).withOpacity(0.5)),
                        ),
                        child: const Text(
                          '🏆 NEW HIGH SCORE!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFFD60A),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ).animate().scale(delay: 600.ms, curve: Curves.elasticOut),
                    ],
                  ],
                ),
              ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2),

              const Spacer(),

              // Buttons
              _ActionBtn(
                label: 'PLAY AGAIN',
                icon: Icons.replay_rounded,
                color: const Color(0xFF00F5A0),
                delay: 700,
                onTap: () => Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const GameScreen(),
                    transitionsBuilder: (_, a, __, child) =>
                        FadeTransition(opacity: a, child: child),
                    transitionDuration: 400.ms,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              _ActionBtn(
                label: 'MAIN MENU',
                icon: Icons.home_rounded,
                color: const Color(0xFF4DA6FF),
                delay: 800,
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MenuScreen()),
                  (r) => false,
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool large;

  const _ScoreRow({
    required this.label,
    required this.value,
    required this.color,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 2,
            color: Color(0xFF8892A4),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: large ? 36 : 22,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: delay))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2, end: 0);
  }
}
