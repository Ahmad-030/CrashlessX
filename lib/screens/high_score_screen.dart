import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/high_score_service.dart';
import 'game_screen.dart';

class HighScoreScreen extends StatefulWidget {
  const HighScoreScreen({super.key});

  @override
  State<HighScoreScreen> createState() => _HighScoreScreenState();
}

class _HighScoreScreenState extends State<HighScoreScreen> {
  int _highScore = 0;
  int _totalGames = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hs = await HighScoreService.getHighScore();
    final tg = await HighScoreService.getTotalGames();
    if (mounted) {
      setState(() {
        _highScore = hs;
        _totalGames = tg;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),

              // Back button
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18, color: Color(0xFF8892A4)),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              const Text('🏆', style: TextStyle(fontSize: 64))
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.elasticOut),

              const SizedBox(height: 16),

              const Text(
                'HIGH SCORE',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: Color(0xFFEEF2FF),
                ),
              ).animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: 40),

              if (_loading)
                const CircularProgressIndicator(color: Color(0xFF00F5A0))
              else ...[
                // Main score display
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFFFFD60A).withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD60A).withOpacity(0.08),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'BEST SCORE',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 3,
                          color: Color(0xFF8892A4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_highScore',
                        style: const TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFFD60A),
                        ),
                      ).animate(delay: 200.ms).scale(
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1, 1),
                          duration: 500.ms,
                          curve: Curves.elasticOut),
                      Text(
                        _highScore == 0 ? 'No score yet!' : 'vehicles safely passed',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF8892A4)),
                      ),
                    ],
                  ),
                ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2),

                const SizedBox(height: 20),

                // Stats row
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: '🎮',
                        label: 'GAMES PLAYED',
                        value: '$_totalGames',
                        color: const Color(0xFF4DA6FF),
                        delay: 300,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: '🚗',
                        label: 'BEST CLEARED',
                        value: '$_highScore',
                        color: const Color(0xFF00F5A0),
                        delay: 400,
                      ),
                    ),
                  ],
                ),
              ],

              const Spacer(),

              // Play Again
              GestureDetector(
                onTap: () => Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const GameScreen(),
                    transitionsBuilder: (_, a, __, child) =>
                        FadeTransition(opacity: a, child: child),
                    transitionDuration: 400.ms,
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00F5A0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF00F5A0).withOpacity(0.5),
                        width: 1.5),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded,
                          color: Color(0xFF00F5A0), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'PLAY NOW',
                        style: TextStyle(
                          color: Color(0xFF00F5A0),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;
  final int delay;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF8892A4),
                letterSpacing: 1),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: delay))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2);
  }
}
