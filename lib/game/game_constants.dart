import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF111827);
  static const Color cardBg = Color(0xFF1A2235);
  static const Color green = Color(0xFF00F5A0);
  static const Color red = Color(0xFFFF3B5C);
  static const Color yellow = Color(0xFFFFD60A);
  static const Color orange = Color(0xFFFF6B35);
  static const Color blue = Color(0xFF4DA6FF);
  static const Color textPrimary = Color(0xFFEEF2FF);
  static const Color textSecondary = Color(0xFF8892A4);
  static const Color road = Color(0xFF1E2535);
  static const Color roadLine = Color(0xFF2D3A4F);
  static const Color grass = Color(0xFF0F1921);
  static const Color ambulance = Color(0xFFFF3B5C);
}

class GameConfig {
  static const int maxCrashes = 3;
  static const double baseSpawnInterval = 2.5; // seconds
  static const double minSpawnInterval = 0.6;
  static const double vehicleBaseSpeed = 120.0; // px/sec
  static const int jamThreshold = 6; // vehicles waiting = jam
  static const int comboThreshold = 5; // safe vehicles for combo
  static const double difficultyIncreaseInterval = 15.0; // seconds
}
