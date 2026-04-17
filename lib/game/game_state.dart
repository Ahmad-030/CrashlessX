import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'vehicle.dart';
import 'game_constants.dart';

class GameState extends ChangeNotifier {
  final Map<Direction, TrafficLightState> lights = {
    Direction.north: TrafficLightState.red,
    Direction.south: TrafficLightState.red,
    Direction.east: TrafficLightState.green,
    Direction.west: TrafficLightState.green,
  };

  List<Vehicle> vehicles = [];
  int score = 0;
  int crashes = 0;
  int combo = 0;
  double trafficMeter = 0.0;
  bool isGameOver = false;
  bool isPaused = false;
  bool isNewHighScore = false;
  double difficultyMultiplier = 1.0;
  double _spawnInterval = GameConfig.baseSpawnInterval;
  double _spawnTimer = 0.0;
  double _difficultyTimer = 0.0;
  double _gameTime = 0.0;
  int _vehicleCounter = 0;

  final Random _random = Random();
  Timer? _gameTimer;

  // ─── position constants (all in 0..1 normalized space) ───────────────────
  // The painter maps t=0 → canvas edge, t=0.5 → center, t=1 → far edge.
  // stopPosition: where vehicles halt at the red light (just before center).
  // We want vehicles to stop ~18 % before center, so 0.5 - 0.18 = 0.32.
  static const double _stopPosition       = 0.32;
  static const double _intersectionEntry  = 0.44;   // entering intersection
  static const double _intersectionExit   = 0.56;   // leaving intersection
  static const double _exitPosition       = 1.0;
  static const double _vehicleGap         = 0.07;   // spacing between queued vehicles

  void startGame() {
    score = 0;
    crashes = 0;
    combo = 0;
    trafficMeter = 0.0;
    isGameOver = false;
    isPaused = false;
    isNewHighScore = false;
    difficultyMultiplier = 1.0;
    _spawnInterval = GameConfig.baseSpawnInterval;
    _spawnTimer = 0.0;
    _difficultyTimer = 0.0;
    _gameTime = 0.0;
    _vehicleCounter = 0;
    vehicles.clear();
    lights[Direction.north] = TrafficLightState.red;
    lights[Direction.south] = TrafficLightState.red;
    lights[Direction.east]  = TrafficLightState.green;
    lights[Direction.west]  = TrafficLightState.green;

    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(
      const Duration(milliseconds: 50),
          (_) => _tick(0.05),
    );
    notifyListeners();
  }

  void _tick(double dt) {
    if (isPaused || isGameOver) return;

    _gameTime      += dt;
    _spawnTimer    += dt;
    _difficultyTimer += dt;

    // Difficulty ramp-up
    if (_difficultyTimer >= GameConfig.difficultyIncreaseInterval) {
      _difficultyTimer = 0;
      difficultyMultiplier = min(difficultyMultiplier + 0.15, 3.0);
      _spawnInterval = max(GameConfig.minSpawnInterval, _spawnInterval - 0.25);
    }

    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnVehicle();
    }

    _updateVehicles(dt);

    final waiting = vehicles.where((v) => v.stopped && !v.crashed).length;
    trafficMeter = min(waiting / GameConfig.jamThreshold, 1.0);

    if (waiting >= GameConfig.jamThreshold && _random.nextDouble() < dt * 0.3) {
      _registerCrash(isJam: true);
    }

    notifyListeners();
  }

  void _spawnVehicle() {
    final count = (_random.nextDouble() < 0.2 * (difficultyMultiplier - 1)) ? 2 : 1;
    for (int i = 0; i < count; i++) {
      final dir = Direction.values[_random.nextInt(Direction.values.length)];

      VehicleType type;
      final roll = _random.nextDouble();
      if (roll < 0.08) {
        type = VehicleType.ambulance;
      } else if (roll < 0.22) {
        type = VehicleType.truck;
      } else if (roll < 0.42) {
        type = VehicleType.bike;
      } else {
        type = VehicleType.car;
      }

      vehicles.add(Vehicle(
        id: 'v${_vehicleCounter++}',
        type: type,
        direction: dir,
        position: 0.0,
        speed: Vehicle.speedForType(type, difficultyMultiplier),
        color: Vehicle.colorForType(type),
      ));
    }
  }

  void _updateVehicles(double dt) {
    for (final v in List<Vehicle>.from(vehicles)) {
      if (v.crashed || v.passed) continue;

      final light        = lights[v.direction]!;
      final isAmbulance  = v.type == VehicleType.ambulance;

      // ── Compute effective stop position (queue behind vehicles ahead) ──
      double effectiveStop = _stopPosition;
      final ahead = vehicles
          .where((o) =>
      o.id != v.id &&
          !o.crashed &&
          !o.passed &&
          o.direction == v.direction &&
          o.position > v.position &&
          o.position <= _stopPosition + 0.15)
          .toList()
        ..sort((a, b) => a.position.compareTo(b.position));

      if (ahead.isNotEmpty) {
        final nearest = ahead.first;
        final queueStop = nearest.position - _vehicleGap;
        if (queueStop < effectiveStop) effectiveStop = queueStop;
      }

      // ── Should this vehicle stop? ──
      final bool shouldStop = light == TrafficLightState.red &&
          !isAmbulance &&
          v.position < _stopPosition + 0.02 &&
          v.position >= effectiveStop - 0.01;

      v.stopped = shouldStop;

      if (!shouldStop) {
        // speed is in px/s; divide by 1000 to get normalized units per tick
        // (assumes an "average" screen of ~800px ≈ 1.0 normalized unit)
        double newPos = v.position + (v.speed * dt) / 800.0;

        // Clamp to stop line if red ahead and haven't passed it
        if (light == TrafficLightState.red && !isAmbulance && newPos >= effectiveStop) {
          newPos = effectiveStop;
          v.stopped = true;
        }
        v.position = newPos;
      }

      // ── Collision detection inside intersection ──
      if (v.position >= _intersectionEntry && v.position <= _intersectionExit) {
        for (final other in vehicles) {
          if (other.id == v.id || other.crashed || other.passed) continue;
          if (other.position >= _intersectionEntry && other.position <= _intersectionExit) {
            if (_areCrossing(v.direction, other.direction)) {
              v.crashed = true;
              other.crashed = true;
              _registerCrash();
              combo = 0;
              break;
            }
          }
        }
      }

      // ── Vehicle exited ──
      if (v.position >= _exitPosition && !v.crashed) {
        v.passed = true;
        score++;
        combo++;
        if (combo >= GameConfig.comboThreshold) score += 2;
      }
    }

    // Remove finished vehicles
    vehicles.removeWhere((v) => v.passed || (v.crashed && v.position > 0.62));
  }

  bool _areCrossing(Direction a, Direction b) {
    final ns = {Direction.north, Direction.south};
    final ew = {Direction.east, Direction.west};
    return (ns.contains(a) && ew.contains(b)) || (ew.contains(a) && ns.contains(b));
  }

  void _registerCrash({bool isJam = false}) {
    crashes++;
    combo = 0;
    if (crashes >= GameConfig.maxCrashes) _endGame();
  }

  void toggleLight(Direction dir) {
    if (isGameOver || isPaused) return;
    if (lights[dir] == TrafficLightState.red) {
      lights[dir] = TrafficLightState.green;
      final opp = _opposite(dir);
      if (lights[opp] == TrafficLightState.green) lights[opp] = TrafficLightState.red;
    } else {
      lights[dir] = TrafficLightState.red;
    }
    notifyListeners();
  }

  Direction _opposite(Direction dir) {
    switch (dir) {
      case Direction.north: return Direction.south;
      case Direction.south: return Direction.north;
      case Direction.east:  return Direction.west;
      case Direction.west:  return Direction.east;
    }
  }

  void setNSGreen() {
    lights[Direction.north] = TrafficLightState.green;
    lights[Direction.south] = TrafficLightState.green;
    lights[Direction.east]  = TrafficLightState.red;
    lights[Direction.west]  = TrafficLightState.red;
    notifyListeners();
  }

  void setEWGreen() {
    lights[Direction.north] = TrafficLightState.red;
    lights[Direction.south] = TrafficLightState.red;
    lights[Direction.east]  = TrafficLightState.green;
    lights[Direction.west]  = TrafficLightState.green;
    notifyListeners();
  }

  void pause()  { isPaused = true;  notifyListeners(); }
  void resume() { isPaused = false; notifyListeners(); }

  void _endGame() {
    isGameOver = true;
    _gameTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  bool get hasAmbulanceWaiting =>
      vehicles.any((v) => v.type == VehicleType.ambulance && v.stopped);
}