import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Back
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF2D3A4F).withOpacity(0.5)),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 18, color: Color(0xFF8892A4)),
                ),
              ),

              const SizedBox(height: 28),

              Center(
                child: Column(
                  children: [
                    // Lottie trophy animation or fallback
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Lottie.asset(
                        'assets/lottie/trophy.json',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF111827),
                            border: Border.all(
                                color: const Color(0xFF4DA6FF), width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4DA6FF).withOpacity(0.3),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: const Center(
                              child:
                              Text('🚦', style: TextStyle(fontSize: 40))),
                        ),
                      ),
                    ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),

                    const SizedBox(height: 16),

                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFEEF2FF), Color(0xFF4DA6FF)],
                      ).createShader(bounds),
                      child: const Text(
                        'CRASHLESS X',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          color: Colors.white,
                        ),
                      ),
                    ).animate(delay: 100.ms).fadeIn(),

                    const SizedBox(height: 6),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4DA6FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF4DA6FF).withOpacity(0.3)),
                      ),
                      child: const Text(
                        'Version 1.0.0',
                        style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF4DA6FF),
                            letterSpacing: 1),
                      ),
                    ).animate(delay: 200.ms).fadeIn(),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              _Section(
                title: 'ABOUT THE GAME',
                delay: 300,
                accentColor: const Color(0xFF00F5A0),
                child: const Text(
                  'CrashlessX is a hypercasual traffic management game where you control traffic signals at a busy city intersection. Prevent crashes, clear the way for ambulances, and keep traffic flowing as chaos escalates!\n\nSurvive as long as possible — 3 crashes and it\'s game over.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFADB5C7),
                    height: 1.7,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _Section(
                title: 'HOW TO PLAY',
                delay: 400,
                accentColor: const Color(0xFF4DA6FF),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HowToRow('🚦', 'Tap N/S or E/W buttons to set which direction gets green light'),
                    _HowToRow('🚗', 'Vehicles stop at red lights and move on green'),
                    _HowToRow('💥', 'Collisions in the intersection = a crash'),
                    _HowToRow('🚑', 'Ambulances can\'t be blocked — clear the way!'),
                    _HowToRow('🔥', 'Traffic gets faster and heavier over time'),
                    _HowToRow('⚠️', 'Too many waiting vehicles causes jam crashes'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _Section(
                title: 'VEHICLE TYPES',
                delay: 500,
                accentColor: const Color(0xFFFFD60A),
                child: Column(
                  children: [
                    _VehicleRow('🚗', 'Car', 'Normal speed, standard vehicle',
                        const Color(0xFF4DA6FF)),
                    _VehicleRow('🏍️', 'Bike', 'Fast and small, slips through gaps',
                        const Color(0xFF00F5A0)),
                    _VehicleRow('🚚', 'Truck', 'Slow but blocks lanes wide',
                        const Color(0xFFFFD60A)),
                    _VehicleRow('🚑', 'Ambulance', 'Priority! Never block ambulances',
                        const Color(0xFFFF3B5C)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _Section(
                title: 'DEVELOPER',
                delay: 600,
                accentColor: const Color(0xFF4DA6FF),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1520),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: const Color(0xFF4DA6FF).withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4DA6FF).withOpacity(0.05),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF4DA6FF).withOpacity(0.15),
                              border: Border.all(
                                  color: const Color(0xFF4DA6FF).withOpacity(0.3)),
                            ),
                            child: const Center(
                              child: Text('👨‍💻', style: TextStyle(fontSize: 20)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Rana Production Hub',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFEEF2FF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.email_outlined,
                              size: 14, color: Color(0xFF4DA6FF)),
                          const SizedBox(width: 8),
                          const Text(
                            'inaamconsole@gmail.com',
                            style: TextStyle(
                                fontSize: 13, color: Color(0xFF4DA6FF)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Building addictive mobile games with clean mechanics and great feel.',
                        style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8892A4),
                            height: 1.6),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final int delay;
  final Color accentColor;

  const _Section({
    required this.title,
    required this.child,
    required this.delay,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2.5,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    )
        .animate(delay: Duration(milliseconds: delay))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }
}

class _HowToRow extends StatelessWidget {
  final String emoji;
  final String text;
  const _HowToRow(this.emoji, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1520),
        borderRadius: BorderRadius.circular(10),
        border:
        Border.all(color: const Color(0xFF1A2235).withOpacity(0.8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFADB5C7),
                  height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleRow extends StatelessWidget {
  final String emoji;
  final String name;
  final String desc;
  final Color color;

  const _VehicleRow(this.emoji, this.name, this.desc, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color)),
                const SizedBox(height: 2),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF8892A4))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}