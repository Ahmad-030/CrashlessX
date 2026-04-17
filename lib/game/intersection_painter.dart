import 'dart:math';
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
    // Guard: don't paint if size is zero (prevents black screen)
    if (size.width == 0 || size.height == 0) return;

    final cx       = size.width  / 2;
    final cy       = size.height / 2;
    // Road width = 18% of the SHORTER side so it looks good on any screen
    final roadW    = min(size.width, size.height) * 0.18;
    final halfRoad = roadW / 2;

    _drawBackground(canvas, size, cx, cy, roadW, halfRoad);
    _drawRoads(canvas, size, cx, cy, roadW, halfRoad);
    _drawRoadMarkings(canvas, size, cx, cy, roadW, halfRoad);
    _drawTrafficLights(canvas, cx, cy, halfRoad);
    _drawVehicles(canvas, size, cx, cy, halfRoad);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BACKGROUND
  // ─────────────────────────────────────────────────────────────────────────
  void _drawBackground(Canvas canvas, Size size, double cx, double cy,
      double roadW, double halfRoad) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = AppColors.grass,
    );

    final blockPaint = Paint()..color = const Color(0xFF0D1520);
    final maxBlockW  = cx - halfRoad - 8;
    final maxBlockH  = cy - halfRoad - 8;
    if (maxBlockW <= 0 || maxBlockH <= 0) return;

    final blockW = maxBlockW * 0.80;
    final blockH = maxBlockH * 0.80;
    final mX     = (maxBlockW - blockW) / 2;
    final mY     = (maxBlockH - blockH) / 2;

    const r = Radius.circular(6);
    for (final rect in [
      Rect.fromLTWH(mX, mY, blockW, blockH),
      Rect.fromLTWH(cx + halfRoad + mX, mY, blockW, blockH),
      Rect.fromLTWH(mX, cy + halfRoad + mY, blockW, blockH),
      Rect.fromLTWH(cx + halfRoad + mX, cy + halfRoad + mY, blockW, blockH),
    ]) {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, r), blockPaint);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ROADS
  // ─────────────────────────────────────────────────────────────────────────
  void _drawRoads(Canvas canvas, Size size, double cx, double cy,
      double roadW, double halfRoad) {
    final roadPaint = Paint()..color = AppColors.road;

    // Horizontal
    canvas.drawRect(
        Rect.fromLTWH(0, cy - halfRoad, size.width, roadW), roadPaint);
    // Vertical
    canvas.drawRect(
        Rect.fromLTWH(cx - halfRoad, 0, roadW, size.height), roadPaint);
    // Intersection box (slightly different shade)
    canvas.drawRect(
      Rect.fromLTWH(cx - halfRoad, cy - halfRoad, roadW, roadW),
      Paint()..color = const Color(0xFF252F42),
    );

    // Kerb lines
    final kerbPaint = Paint()
      ..color = const Color(0xFF2D3A4F)
      ..strokeWidth = 1.5;
    // Horizontal kerbs
    canvas.drawLine(Offset(0, cy - halfRoad), Offset(size.width, cy - halfRoad), kerbPaint);
    canvas.drawLine(Offset(0, cy + halfRoad), Offset(size.width, cy + halfRoad), kerbPaint);
    // Vertical kerbs
    canvas.drawLine(Offset(cx - halfRoad, 0), Offset(cx - halfRoad, size.height), kerbPaint);
    canvas.drawLine(Offset(cx + halfRoad, 0), Offset(cx + halfRoad, size.height), kerbPaint);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ROAD MARKINGS (dashes + stop lines)
  // ─────────────────────────────────────────────────────────────────────────
  void _drawRoadMarkings(Canvas canvas, Size size, double cx, double cy,
      double roadW, double halfRoad) {
    final dashPaint = Paint()
      ..color = AppColors.roadLine
      ..strokeWidth = 2;

    const dashLen = 14.0;
    const gapLen  = 10.0;
    const step    = dashLen + gapLen;

    // Horizontal centre dashes (skip the intersection box)
    double x = 0;
    while (x < size.width) {
      final x2 = x + dashLen;
      if (x2 <= cx - halfRoad || x >= cx + halfRoad) {
        canvas.drawLine(Offset(x, cy), Offset(x2, cy), dashPaint);
      }
      x += step;
    }

    // Vertical centre dashes
    double y = 0;
    while (y < size.height) {
      final y2 = y + dashLen;
      if (y2 <= cy - halfRoad || y >= cy + halfRoad) {
        canvas.drawLine(Offset(cx, y), Offset(cx, y2), dashPaint);
      }
      y += step;
    }

    // Stop lines — placed at stopPosition (0.32) distance from edge
    // stopPos=0.32 in normalized coords → pixel distance from near edge
    // For north: near edge = top (y=0), t=0.32 → y = 0.32 * size.height
    // But our _stopPosition constant (0.32) is in game_state; mirror it here:
    const stopT = 0.32;
    final stopPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 2.5;

    // North lane stop line (vehicle comes from top)
    final northY = stopT * size.height;
    canvas.drawLine(
        Offset(cx, northY), Offset(cx + halfRoad, northY), stopPaint);

    // South lane stop line (vehicle comes from bottom)
    final southY = (1.0 - stopT) * size.height;
    canvas.drawLine(
        Offset(cx - halfRoad, southY), Offset(cx, southY), stopPaint);

    // East lane stop line (vehicle comes from right)
    final eastX = (1.0 - stopT) * size.width;
    canvas.drawLine(
        Offset(eastX, cy), Offset(eastX, cy + halfRoad), stopPaint);

    // West lane stop line (vehicle comes from left)
    final westX = stopT * size.width;
    canvas.drawLine(
        Offset(westX, cy - halfRoad), Offset(westX, cy), stopPaint);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TRAFFIC LIGHTS
  // ─────────────────────────────────────────────────────────────────────────
  void _drawTrafficLights(Canvas canvas, double cx, double cy, double halfRoad) {
    // Place lights just outside the intersection corners
    final pad = halfRoad + 6;
    final lightPositions = {
      Direction.north: Offset(cx + 4,        cy - pad - 34),
      Direction.south: Offset(cx - 18,       cy + pad + 4),
      Direction.east:  Offset(cx + pad + 4,  cy + 4),
      Direction.west:  Offset(cx - pad - 18, cy - 34),
    };

    lightPositions.forEach((dir, pos) {
      _drawLight(canvas, pos, lights[dir]!);
    });
  }

  void _drawLight(Canvas canvas, Offset pos, TrafficLightState state) {
    const boxW = 14.0;
    const boxH = 32.0;

    // Housing
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pos.dx, pos.dy, boxW, boxH),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF1A2235),
    );

    final isRed   = state == TrafficLightState.red;
    final isGreen = state == TrafficLightState.green;
    final midX    = pos.dx + boxW / 2;

    // Red bulb
    canvas.drawCircle(Offset(midX, pos.dy + 8), 5,
        Paint()..color = isRed ? AppColors.red : AppColors.red.withOpacity(0.18));
    // Yellow bulb
    canvas.drawCircle(Offset(midX, pos.dy + 16), 5,
        Paint()..color = AppColors.yellow.withOpacity(0.18));
    // Green bulb
    canvas.drawCircle(Offset(midX, pos.dy + 24), 5,
        Paint()..color = isGreen ? AppColors.green : AppColors.green.withOpacity(0.18));

    // Glow
    final glowCenter = isGreen ? Offset(midX, pos.dy + 24) : Offset(midX, pos.dy + 8);
    final glowColor  = isGreen ? AppColors.green : AppColors.red;
    canvas.drawCircle(
      glowCenter,
      10,
      Paint()
        ..color = glowColor.withOpacity(0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // VEHICLES
  // ─────────────────────────────────────────────────────────────────────────
  void _drawVehicles(Canvas canvas, Size size, double cx, double cy, double halfRoad) {
    for (final v in vehicles) {
      if (v.passed) continue;
      final pos = _vehiclePosition(v, size, cx, cy, halfRoad);
      _drawVehicle(canvas, v, pos);
    }
  }

  /// Convert normalised [0..1] position to canvas Offset.
  ///
  /// The game logic treats:
  ///   t = 0.0  → spawn edge of canvas
  ///   t = 0.5  → centre of canvas (intersection)
  ///   t = 1.0  → exit edge of canvas
  ///
  /// Each direction travels in its own lane (offset from centre line).
  Offset _vehiclePosition(
      Vehicle v, Size size, double cx, double cy, double halfRoad) {
    final t       = v.position.clamp(0.0, 1.0);
    final laneOff = halfRoad * 0.45; // lane offset from road centre

    switch (v.direction) {
      case Direction.north:
      // Spawns at top (y=0), moves downward → exits at y=size.height
        return Offset(cx + laneOff, t * size.height);

      case Direction.south:
      // Spawns at bottom (y=size.height), moves upward → exits at y=0
        return Offset(cx - laneOff, size.height - t * size.height);

      case Direction.east:
      // Spawns at right (x=size.width), moves leftward → exits at x=0
        return Offset(size.width - t * size.width, cy + laneOff);

      case Direction.west:
      // Spawns at left (x=0), moves rightward → exits at x=size.width
        return Offset(t * size.width, cy - laneOff);
    }
  }

  void _drawVehicle(Canvas canvas, Vehicle v, Offset pos) {
    if (v.crashed) {
      // Explosion
      canvas.drawCircle(
        pos,
        22,
        Paint()
          ..color = AppColors.orange.withOpacity(0.65)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
      canvas.drawCircle(pos, 11, Paint()..color = AppColors.yellow.withOpacity(0.9));
      return;
    }

    final isNS = v.direction == Direction.north || v.direction == Direction.south;
    final w    = isNS ? v.size * 0.65 : v.size;
    final h    = isNS ? v.size        : v.size * 0.65;

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos.translate(2, 3), width: w, height: h),
        const Radius.circular(4),
      ),
      Paint()
        ..color = Colors.black.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: w, height: h),
        const Radius.circular(4),
      ),
      Paint()..color = v.color,
    );

    // Windshield
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: pos,
          width:  isNS ? w * 0.55 : w * 0.45,
          height: isNS ? h * 0.30 : h * 0.40,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withOpacity(0.28),
    );

    // Ambulance cross
    if (v.type == VehicleType.ambulance) {
      final cp = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(pos.dx, pos.dy - 6), Offset(pos.dx, pos.dy + 6), cp);
      canvas.drawLine(Offset(pos.dx - 6, pos.dy), Offset(pos.dx + 6, pos.dy), cp);
    }

    // Stopped glow (red brake light)
    if (v.stopped) {
      canvas.drawCircle(
        pos,
        w / 2 + 5,
        Paint()
          ..color = AppColors.red.withOpacity(0.40)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  @override
  bool shouldRepaint(IntersectionPainter old) => true;
}