import 'package:flutter/material.dart';
import 'game_constants.dart';

enum VehicleType { car, bike, truck, ambulance }
enum Direction { north, south, east, west }
enum TrafficLightState { red, green, yellow }

class Vehicle {
  final String id;
  final VehicleType type;
  final Direction direction;
  double position; // 0.0 = spawn point, 1.0 = exit
  bool stopped;
  bool crashed;
  bool passed;
  double speed;
  final Color color;

  Vehicle({
    required this.id,
    required this.type,
    required this.direction,
    this.position = 0.0,
    this.stopped = false,
    this.crashed = false,
    this.passed = false,
    required this.speed,
    required this.color,
  });

  static Color colorForType(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return const Color(0xFF4DA6FF);
      case VehicleType.bike:
        return const Color(0xFF00F5A0);
      case VehicleType.truck:
        return const Color(0xFFFFD60A);
      case VehicleType.ambulance:
        return const Color(0xFFFF3B5C);
    }
  }

  static double speedForType(VehicleType type, double difficultyMultiplier) {
    final base = GameConfig.vehicleBaseSpeed * difficultyMultiplier;
    switch (type) {
      case VehicleType.car:
        return base;
      case VehicleType.bike:
        return base * 1.5;
      case VehicleType.truck:
        return base * 0.6;
      case VehicleType.ambulance:
        return base * 1.3;
    }
  }

  double get size {
    switch (type) {
      case VehicleType.car:
        return 28.0;
      case VehicleType.bike:
        return 18.0;
      case VehicleType.truck:
        return 36.0;
      case VehicleType.ambulance:
        return 30.0;
    }
  }

  String get emoji {
    switch (type) {
      case VehicleType.car:
        return '🚗';
      case VehicleType.bike:
        return '🏍️';
      case VehicleType.truck:
        return '🚚';
      case VehicleType.ambulance:
        return '🚑';
    }
  }
}
