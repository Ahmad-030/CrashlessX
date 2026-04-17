import 'package:flutter/material.dart';
import 'vehicle.dart';
import 'game_constants.dart';

class IntersectionPainter extends CustomPainter {
  final List<Vehicle> vehicles;
  final Map<Direction, TrafficLightState> lights;
  final double animTick;

  IntersectionPainter({
    required this.vehicles,
    required this.lights,
    required this.animTick,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final roadW = size.width * 0.18;
    final halfRoad = roadW / 2;

    _drawBackground(canvas, size, cx, cy, roadW, halfRoad);
    _drawRoads(canvas, size, cx, cy, roadW, halfRoad);
    _drawRoadMarkings(canvas, size, cx, cy, roadW, halfRoad);
    _drawTrafficLights(canvas, size, cx, cy, halfRoad);
    _drawVehicles(canvas, size, cx, cy, halfRoad);
  }

  void _drawBackground(Canvas canvas, Size size, double cx, double cy, double roadW, double halfRoad) {
    // Grass/city blocks
    final grassPaint = Paint()..color = AppColors.grass;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), grassPaint);

    // City block decorations
    final blockPaint = Paint()..color = const Color(0xFF0D1520);
    final blockSize = (cx - halfRoad) * 0.7;
    final margin = (cx - halfRoad - blockSize) / 2;

    // 4 blocks
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(margin, margin, blockSize, blockSize),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + halfRoad + margin, margin, blockSize, blockSize),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(margin, cy + halfRoad + margin, blockSize, blockSize),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + halfRoad + margin, cy + halfRoad + margin, blockSize, blockSize),
        const Radius.circular(4),
      ),
      blockPaint,
    );
  }

  void _drawRoads(Canvas canvas, Size size, double cx, double cy, double roadW, double halfRoad) {
    final roadPaint = Paint()..color = AppColors.road;

    // Horizontal road
    canvas.drawRect(Rect.fromLTWH(0, cy - halfRoad, size.width, roadW), roadPaint);
    // Vertical road
    canvas.drawRect(Rect.fromLTWH(cx - halfRoad, 0, roadW, size.height), roadPaint);

    // Intersection box
    final intersectPaint = Paint()..color = const Color(0xFF252F42);
    canvas.drawRect(
      Rect.fromLTWH(cx - halfRoad, cy - halfRoad, roadW, roadW),
      intersectPaint,
    );
  }

  void _drawRoadMarkings(Canvas canvas, Size size, double cx, double cy, double roadW, double halfRoad) {
    final dashPaint = Paint()
      ..color = AppColors.roadLine
      ..strokeWidth = 2;

    const dashLen = 12.0;
    const gapLen = 10.0;
    const double step = dashLen + gapLen;

    // Horizontal center dashes
    double x = 0;
    while (x < size.width) {
      if (x < cx - halfRoad || x > cx + halfRoad) {
        canvas.drawLine(Offset(x, cy), Offset(x + dashLen, cy), dashPaint);
      }
      x += step;
    }

    // Vertical center dashes
    double y = 0;
    while (y < size.height) {
      if (y < cy - halfRoad || y > cy + halfRoad) {
        canvas.drawLine(Offset(cx, y), Offset(cx, y + dashLen), dashPaint);
      }
      y += step;
    }

    // Stop lines
    final stopPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 3;

    final stopOffset = halfRoad + 18.0;
    // North stop line
    canvas.drawLine(
      Offset(cx - halfRoad, cy - stopOffset),
      Offset(cx + halfRoad, cy - stopOffset),
      stopPaint,
    );
    // South stop line
    canvas.drawLine(
      Offset(cx - halfRoad, cy + stopOffset),
      Offset(cx + halfRoad, cy + stopOffset),
      stopPaint,
    );
    // West stop line
    canvas.drawLine(
      Offset(cx - stopOffset, cy - halfRoad),
      Offset(cx - stopOffset, cy + halfRoad),
      stopPaint,
    );
    // East stop line
    canvas.drawLine(
      Offset(cx + stopOffset, cy - halfRoad),
      Offset(cx + stopOffset, cy + halfRoad),
      stopPaint,
    );
  }

  void _drawTrafficLights(Canvas canvas, Size size, double cx, double cy, double halfRoad) {
    final lightPositions = {
      Direction.north: Offset(cx + halfRoad + 8, cy - halfRoad - 40),
      Direction.south: Offset(cx - halfRoad - 22, cy + halfRoad + 8),
      Direction.east: Offset(cx + halfRoad + 8, cy + halfRoad + 8),
      Direction.west: Offset(cx - halfRoad - 40, cy - halfRoad - 22),
    };

    lightPositions.forEach((dir, pos) {
      _drawLight(canvas, pos, lights[dir]!);
    });
  }

  void _drawLight(Canvas canvas, Offset pos, TrafficLightState state) {
    const boxW = 14.0;
    const boxH = 30.0;
    const radius = Radius.circular(3);

    final boxPaint = Paint()..color = const Color(0xFF1A2235);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pos.dx, pos.dy, boxW, boxH),
        radius,
      ),
      boxPaint,
    );

    final redActive = state == TrafficLightState.red;
    final greenActive = state == TrafficLightState.green;

    // Red bulb
    canvas.drawCircle(
      Offset(pos.dx + boxW / 2, pos.dy + 8),
      5,
      Paint()..color = redActive ? AppColors.red : AppColors.red.withOpacity(0.2),
    );

    // Yellow bulb
    canvas.drawCircle(
      Offset(pos.dx + boxW / 2, pos.dy + 15),
      5,
      Paint()..color = AppColors.yellow.withOpacity(0.2),
    );

    // Green bulb
    canvas.drawCircle(
      Offset(pos.dx + boxW / 2, pos.dy + 22),
      5,
      Paint()..color = greenActive ? AppColors.green : AppColors.green.withOpacity(0.2),
    );

    // Glow effect
    if (greenActive) {
      canvas.drawCircle(
        Offset(pos.dx + boxW / 2, pos.dy + 22),
        9,
        Paint()
          ..color = AppColors.green.withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    } else {
      canvas.drawCircle(
        Offset(pos.dx + boxW / 2, pos.dy + 8),
        9,
        Paint()
          ..color = AppColors.red.withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  void _drawVehicles(Canvas canvas, Size size, double cx, double cy, double halfRoad) {
    for (final v in vehicles) {
      if (v.passed) continue;
      final pos = _vehiclePosition(v, size, cx, cy, halfRoad);
      _drawVehicle(canvas, v, pos);
    }
  }

  Offset _vehiclePosition(Vehicle v, Size size, double cx, double cy, double halfRoad) {
    // position 0 = spawn (edge), 1 = exit (other edge)
    // Stop line is at halfRoad+18 from center. At stopPosition=0.38, vehicle should be at that line.
    // Map: 0 = edge of canvas, ~0.38 = stop line, 0.5 = center, 1 = other edge
    final t = v.position;
    final stopLineDist = halfRoad + 22.0; // distance from center where stop line is drawn
    switch (v.direction) {
      case Direction.north:
      // Travels top→bottom, lane offset slightly right
        final y = size.height - t * size.height;
        return Offset(cx + halfRoad * 0.45, y);
      case Direction.south:
      // Travels bottom→top, lane offset slightly left
        final y = t * size.height;
        return Offset(cx - halfRoad * 0.45, y);
      case Direction.east:
      // Right→left, lane slightly below center
        final x = size.width - t * size.width;
        return Offset(x, cy + halfRoad * 0.45);
      case Direction.west:
      // Left→right, lane slightly above center
        final x = t * size.width;
        return Offset(x, cy - halfRoad * 0.45);
    }
  }

  void _drawVehicle(Canvas canvas, Vehicle v, Offset pos) {
    if (v.crashed) {
      // Draw crash explosion
      final crashPaint = Paint()
        ..color = AppColors.orange.withOpacity(0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(pos, 20, crashPaint);
      final innerPaint = Paint()..color = AppColors.yellow.withOpacity(0.9);
      canvas.drawCircle(pos, 10, innerPaint);
      return;
    }

    final halfSize = v.size / 2;
    final isNS = v.direction == Direction.north || v.direction == Direction.south;

    // Vehicle body
    final bodyPaint = Paint()..color = v.color;
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: pos.translate(2, 2),
          width: isNS ? v.size * 0.65 : v.size,
          height: isNS ? v.size : v.size * 0.65,
        ),
        const Radius.circular(4),
      ),
      shadowPaint,
    );

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: pos,
          width: isNS ? v.size * 0.65 : v.size,
          height: isNS ? v.size : v.size * 0.65,
        ),
        const Radius.circular(4),
      ),
      bodyPaint,
    );

    // Windshield highlight
    final wPaint = Paint()..color = Colors.white.withOpacity(0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: pos,
          width: isNS ? v.size * 0.35 : v.size * 0.45,
          height: isNS ? v.size * 0.3 : v.size * 0.25,
        ),
        const Radius.circular(2),
      ),
      wPaint,
    );

    // Ambulance cross
    if (v.type == VehicleType.ambulance) {
      final crossPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(pos.dx, pos.dy - 5),
        Offset(pos.dx, pos.dy + 5),
        crossPaint,
      );
      canvas.drawLine(
        Offset(pos.dx - 5, pos.dy),
        Offset(pos.dx + 5, pos.dy),
        crossPaint,
      );
    }

    // Stopped indicator
    if (v.stopped) {
      final stopGlow = Paint()
        ..color = AppColors.red.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(pos, halfSize + 4, stopGlow);
    }
  }

  @override
  bool shouldRepaint(IntersectionPainter oldDelegate) => true;
}