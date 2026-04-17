import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'vehicle.dart';
import 'game_constants.dart';

class GameState extends ChangeNotifier {
  // Traffic lights per direction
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
  double trafficMeter = 0.0; // 0.0 - 1.0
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
    lights[Direction.east] = TrafficLightState.green;
    lights[Direction.west] = TrafficLightState.green;

    const tickRate = Duration(milliseconds: 50); // 20 fps logic
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(tickRate, (_) => _tick(0.05));
    notifyListeners();
  }

  void _tick(double dt) {
    if (isPaused || isGameOver) return;

    _gameTime += dt;
    _spawnTimer += dt;
    _difficultyTimer += dt;

    // Difficulty scaling
    if (_difficultyTimer >= GameConfig.difficultyIncreaseInterval) {
      _difficultyTimer = 0;
      difficultyMultiplier = min(difficultyMultiplier + 0.15, 3.0);
      _spawnInterval = max(
        GameConfig.minSpawnInterval,
        _spawnInterval - 0.25,
      );
    }

    // Spawn vehicles
    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnVehicle();
    }

    // Move vehicles
    _updateVehicles(dt);

    // Update traffic meter
    final waiting = vehicles.where((v) => v.stopped && !v.crashed).length;
    trafficMeter = min(waiting / GameConfig.jamThreshold, 1.0);

    // Traffic jam penalty
    if (waiting >= GameConfig.jamThreshold && _random.nextDouble() < dt * 0.3) {
      _registerCrash(isJam: true);
    }

    notifyListeners();
  }

  void _spawnVehicle() {
    // Random burst: occasionally spawn 2
    final count = (_random.nextDouble() < 0.2 * (difficultyMultiplier - 1)) ? 2 : 1;
    for (int i = 0; i < count; i++) {
      final directions = Direction.values;
      final dir = directions[_random.nextInt(directions.length)];

      // Ambulance chance increases slightly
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

      final v = Vehicle(
        id: 'v${_vehicleCounter++}',
        type: type,
        direction: dir,
        speed: Vehicle.speedForType(type, difficultyMultiplier),
        color: Vehicle.colorForType(type),
      );
      vehicles.add(v);
    }
  }

  void _updateVehicles(double dt) {
    // Stop position: vehicles stop right at the stop line near signal
    // 0.38 = stop line position (just before the intersection)
    const stopPosition = 0.38;
    const exitPosition = 1.0;
    const intersectionEntry = 0.42;
    const intersectionExit = 0.60;

    // Build a list of stopped vehicle positions per direction for queuing
    final Map<Direction, List<double>> stoppedPositions = {};
    for (final dir in Direction.values) {
      stoppedPositions[dir] = vehicles
          .where((v) => !v.crashed && !v.passed && v.stopped && v.direction == dir)
          .map((v) => v.position)
          .toList()
        ..sort((a, b) => b.compareTo(a)); // highest position first (closest to signal)
    }

    for (final v in List.from(vehicles)) {
      if (v.crashed || v.passed) continue;

      final light = lights[v.direction]!;
      final isAmbulance = v.type == VehicleType.ambulance;

      // Calculate effective stop position for this vehicle (queue behind other stopped cars)
      double effectiveStopPos = stopPosition;
      final sameDir = vehicles
          .where((other) =>
      other.id != v.id &&
          !other.crashed &&
          !other.passed &&
          other.direction == v.direction &&
          other.position > v.position &&
          other.position <= stopPosition + 0.10)
          .toList();
      if (sameDir.isNotEmpty) {
        // Find the vehicle immediately ahead and queue behind it
        sameDir.sort((a, b) => a.position.compareTo(b.position));
        final ahead = sameDir.first;
        final vehicleGap = 0.06; // gap between queued vehicles
        final queueStop = ahead.position - vehicleGap;
        if (queueStop < effectiveStopPos) {
          effectiveStopPos = queueStop;
        }
      }

      // Check if vehicle should stop at light (stop close to signal/stop line)
      bool shouldStop = false;
      if (light == TrafficLightState.red && !isAmbulance) {
        // Only stop if approaching the stop zone (not already past it)
        if (v.position < stopPosition + 0.015 && v.position >= effectiveStopPos - 0.01) {
          shouldStop = true;
        }
      }

      v.stopped = shouldStop;

      if (!shouldStop) {
        double newPos = v.position + (v.speed * dt) / 400.0;
        // Don't overshoot the stop line if red light ahead
        if (light == TrafficLightState.red && !isAmbulance && newPos >= effectiveStopPos) {
          newPos = effectiveStopPos;
          v.stopped = true;
        }
        v.position = newPos;
      }

      // Collision detection: two vehicles in intersection at same time from crossing directions
      if (v.position >= intersectionEntry && v.position <= intersectionExit) {
        for (final other in vehicles) {
          if (other.id == v.id || other.crashed || other.passed) continue;
          if (other.position >= intersectionEntry && other.position <= intersectionExit) {
            // Crossing directions collide
            if (_areCrossing(v.direction, other.direction)) {
              _registerCrash();
              v.crashed = true;
              other.crashed = true;
              combo = 0;
              break;
            }
          }
        }
      }

      // Vehicle exited
      if (v.position >= exitPosition && !v.crashed) {
        v.passed = true;
        score++;
        combo++;

        // Combo bonus
        if (combo >= GameConfig.comboThreshold) {
          score += 2;
        }

        // Ambulance blocked penalty (if it waited too long)
        if (v.type == VehicleType.ambulance) {
          // Ambulance passed = good, no penalty
        }
      }
    }

    // Ambulance blocked check: if ambulance stopped for too long
    for (final v in vehicles) {
      if (v.type == VehicleType.ambulance && v.stopped) {
        // Penalty after a short grace period — tracked by position stagnation
        // Simplified: ambulance generates a crash warning (handled in UI)
      }
    }

    // Remove old vehicles
    vehicles.removeWhere((v) => v.passed || (v.crashed && v.position > 0.6));
  }

  bool _areCrossing(Direction a, Direction b) {
    // NS cross EW
    final ns = {Direction.north, Direction.south};
    final ew = {Direction.east, Direction.west};
    return (ns.contains(a) && ew.contains(b)) || (ew.contains(a) && ns.contains(b));
  }

  void _registerCrash({bool isJam = false}) {
    crashes++;
    combo = 0;
    if (crashes >= GameConfig.maxCrashes) {
      _endGame();
    }
  }

  void toggleLight(Direction dir) {
    if (isGameOver || isPaused) return;
    final current = lights[dir]!;
    if (current == TrafficLightState.red) {
      lights[dir] = TrafficLightState.green;
      // Auto-set opposite to red if same axis
      final opposite = _opposite(dir);
      if (lights[opposite] == TrafficLightState.green) {
        lights[opposite] = TrafficLightState.red;
      }
    } else {
      lights[dir] = TrafficLightState.red;
    }
    notifyListeners();
  }

  Direction _opposite(Direction dir) {
    switch (dir) {
      case Direction.north: return Direction.south;
      case Direction.south: return Direction.north;
      case Direction.east: return Direction.west;
      case Direction.west: return Direction.east;
    }
  }

  void setNSGreen() {
    lights[Direction.north] = TrafficLightState.green;
    lights[Direction.south] = TrafficLightState.green;
    lights[Direction.east] = TrafficLightState.red;
    lights[Direction.west] = TrafficLightState.red;
    notifyListeners();
  }

  void setEWGreen() {
    lights[Direction.north] = TrafficLightState.red;
    lights[Direction.south] = TrafficLightState.red;
    lights[Direction.east] = TrafficLightState.green;
    lights[Direction.west] = TrafficLightState.green;
    notifyListeners();
  }

  void pause() {
    isPaused = true;
    notifyListeners();
  }

  void resume() {
    isPaused = false;
    notifyListeners();
  }

  void _endGame() async {
    isGameOver = true;
    _gameTimer?.cancel();
    notifyListeners();
  }

  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  bool get hasAmbulanceWaiting =>
      vehicles.any((v) => v.type == VehicleType.ambulance && v.stopped);
}