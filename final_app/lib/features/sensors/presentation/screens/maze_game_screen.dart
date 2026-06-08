import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

import '../../../../core/constants/app_colors.dart';

class MazeGameScreen extends StatefulWidget {
  const MazeGameScreen({super.key});

  @override
  State<MazeGameScreen> createState() => _MazeGameScreenState();
}

class _MazeGameScreenState extends State<MazeGameScreen>
    with SingleTickerProviderStateMixin {
  static const double _ballRadius = 0.22;
  static const List<_MazeLevel> _levels = [
    _MazeLevel(number: 1, size: 7, seed: 12, enemySpeed: 0, title: 'Inicio'),
    _MazeLevel(number: 2, size: 9, seed: 43, enemySpeed: 0, title: 'Cruces'),
    _MazeLevel(number: 3, size: 11, seed: 88, enemySpeed: 0.82, title: 'Caza'),
    _MazeLevel(
      number: 4,
      size: 15,
      seed: 124,
      enemySpeed: 1.02,
      title: 'Presion',
    ),
    _MazeLevel(
      number: 5,
      size: 21,
      seed: 202,
      enemySpeed: 1.18,
      title: 'Extremo',
    ),
  ];

  StreamSubscription<AccelerometerEvent>? _accelSubscription;
  late final Ticker _ticker;

  _MazeMap _currentMap = _MazeMap.generate(_levels.first);
  _MazeMap get _map => _currentMap;

  Duration _lastElapsed = Duration.zero;
  Offset _tilt = Offset.zero;
  Offset _velocity = Offset.zero;
  Offset _player = Offset.zero;
  Offset _enemy = Offset.zero;
  List<Point<int>> _enemyPath = const [];

  int _levelIndex = 0;
  bool _sensorAvailable = true;
  bool _transitioning = false;
  bool _finished = false;
  bool _caught = false;
  double _pathTimer = 0;

  @override
  void initState() {
    super.initState();
    _loadLevel(0, notify: false);
    _ticker = createTicker(_tick)..start();
    _accelSubscription = accelerometerEventStream()
        .handleError((_) {
          if (mounted) setState(() => _sensorAvailable = false);
        })
        .listen((event) {
          if (!mounted) return;
          _tilt = Offset(-event.x, event.y);
        });
  }

  void _loadLevel(int index, {bool notify = true}) {
    final level = _levels[index];
    _currentMap = _MazeMap.generate(level);
    _levelIndex = index;
    _player = _currentMap.start;
    _enemy = _currentMap.enemyStart;
    _velocity = Offset.zero;
    _enemyPath = const [];
    _pathTimer = 0;
    _transitioning = false;
    _caught = false;
    if (notify && mounted) setState(() {});
  }

  void _tick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }

    final dt = ((elapsed - _lastElapsed).inMicroseconds / 1000000)
        .clamp(0.0, 0.034)
        .toDouble();
    _lastElapsed = elapsed;

    if (_finished || _transitioning || _caught) return;

    _stepPlayer(dt);
    if (_currentLevel.hasEnemy) _stepEnemy(dt);
    _checkGoal();
    _checkEnemyCollision();

    if (mounted) setState(() {});
  }

  _MazeLevel get _currentLevel => _levels[_levelIndex];

  void _stepPlayer(double dt) {
    final input = Offset(
      _tilt.dx.clamp(-7.0, 7.0).toDouble(),
      _tilt.dy.clamp(-7.0, 7.0).toDouble(),
    );
    _velocity += input * 1.42 * dt;

    final friction = pow(0.84, dt * 60).toDouble();
    _velocity *= friction;

    final maxSpeed = 2.25 + (_levelIndex * 0.16);
    final speed = _velocity.distance;
    if (speed > maxSpeed) {
      _velocity = Offset.fromDirection(_velocity.direction, maxSpeed);
    }

    _moveBall(_velocity * dt);
  }

  void _moveBall(Offset delta) {
    if (delta == Offset.zero) return;

    var nextX = _player.dx + delta.dx;
    final row = _map.rowFor(_player.dy);
    final col = _map.colFor(_player.dx);
    final cell = _map.cells[row][col];

    if (delta.dx > 0 && nextX + _ballRadius > col + 1 && cell.right) {
      nextX = col + 1 - _ballRadius;
      _velocity = Offset(0, _velocity.dy);
    } else if (delta.dx < 0 && nextX - _ballRadius < col && cell.left) {
      nextX = col + _ballRadius;
      _velocity = Offset(0, _velocity.dy);
    }

    nextX = nextX.clamp(_ballRadius, _map.size - _ballRadius).toDouble();
    _player = Offset(nextX, _player.dy);

    var nextY = _player.dy + delta.dy;
    final nextRow = _map.rowFor(_player.dy);
    final nextCol = _map.colFor(_player.dx);
    final nextCell = _map.cells[nextRow][nextCol];

    if (delta.dy > 0 && nextY + _ballRadius > nextRow + 1 && nextCell.bottom) {
      nextY = nextRow + 1 - _ballRadius;
      _velocity = Offset(_velocity.dx, 0);
    } else if (delta.dy < 0 && nextY - _ballRadius < nextRow && nextCell.top) {
      nextY = nextRow + _ballRadius;
      _velocity = Offset(_velocity.dx, 0);
    }

    nextY = nextY.clamp(_ballRadius, _map.size - _ballRadius).toDouble();
    _player = Offset(_player.dx, nextY);
  }

  void _stepEnemy(double dt) {
    _pathTimer -= dt;
    if (_pathTimer <= 0) {
      _enemyPath = _map.pathBetween(_enemy, _player);
      _pathTimer = 0.16;
    }

    if (_enemyPath.length < 2) return;

    final target = _map.centerOf(_enemyPath[1]);
    final direction = target - _enemy;
    final distance = direction.distance;
    if (distance < 0.01) return;

    final step = _currentLevel.enemySpeed * dt;
    _enemy += direction / distance * min(step, distance);
  }

  void _checkGoal() {
    if ((_player - _map.goal).distance > 0.42) return;
    _completeLevel();
  }

  Future<void> _completeLevel() async {
    if (_transitioning) return;
    _transitioning = true;
    await _vibrate(130);

    if (!mounted) return;
    if (_levelIndex == _levels.length - 1) {
      setState(() => _finished = true);
      return;
    }

    await Future.delayed(const Duration(milliseconds: 520));
    if (mounted) _loadLevel(_levelIndex + 1);
  }

  void _checkEnemyCollision() {
    if (!_currentLevel.hasEnemy || (_player - _enemy).distance > 0.46) return;
    _caught = true;
    _vibrate(220);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Te alcanzo. Reiniciando el escenario...'),
        backgroundColor: AppColors.error,
      ),
    );
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _player = _map.start;
        _enemy = _map.enemyStart;
        _velocity = Offset.zero;
        _enemyPath = const [];
        _caught = false;
      });
    });
  }

  void _resetGame() {
    setState(() {
      _finished = false;
      _loadLevel(0, notify: false);
    });
  }

  void _resetLevel() {
    setState(() {
      _finished = false;
      _player = _map.start;
      _enemy = _map.enemyStart;
      _velocity = Offset.zero;
      _enemyPath = const [];
      _caught = false;
      _transitioning = false;
    });
  }

  void _manualNudge(DragUpdateDetails details, double boardSize) {
    if (boardSize <= 0) return;
    final cellsDelta = Offset(
      details.delta.dx / boardSize * _map.size,
      details.delta.dy / boardSize * _map.size,
    );
    _velocity = Offset.zero;
    _moveBall(cellsDelta);
    setState(() {});
  }

  Future<void> _vibrate(int duration) async {
    try {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: duration);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = _currentLevel;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Laberinto Sensor'),
        actions: [
          IconButton(
            tooltip: 'Reiniciar nivel',
            onPressed: _resetLevel,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Reiniciar juego',
            onPressed: _resetGame,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
          children: [
            _MazeStats(level: level, sensorAvailable: _sensorAvailable),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final boardSize = constraints.maxWidth;
                return GestureDetector(
                  onPanUpdate: (details) => _manualNudge(details, boardSize),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CustomPaint(
                      painter: _MazePainter(
                        map: _map,
                        player: _player,
                        enemy: _enemy,
                        showEnemy: level.hasEnemy,
                        finished: _finished,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _MazeStatus(
              level: level,
              finished: _finished,
              transitioning: _transitioning,
              sensorAvailable: _sensorAvailable,
            ),
          ],
        ),
      ),
    );
  }
}

class _MazeStats extends StatelessWidget {
  final _MazeLevel level;
  final bool sensorAvailable;

  const _MazeStats({required this.level, required this.sensorAvailable});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MazeMetric(
            label: 'Escenario',
            value: '${level.number}/5',
            icon: Icons.flag_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MazeMetric(
            label: 'Tamano',
            value: '${level.size}x${level.size}',
            icon: Icons.grid_on_rounded,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MazeMetric(
            label: 'Sensor',
            value: sensorAvailable ? 'Activo' : 'Manual',
            icon: sensorAvailable
                ? Icons.sensors_rounded
                : Icons.touch_app_rounded,
            color: sensorAvailable ? AppColors.accent : AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _MazeMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MazeMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MazeStatus extends StatelessWidget {
  final _MazeLevel level;
  final bool finished;
  final bool transitioning;
  final bool sensorAvailable;

  const _MazeStatus({
    required this.level,
    required this.finished,
    required this.transitioning,
    required this.sensorAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final title = finished
        ? 'Completaste los 5 laberintos'
        : transitioning
        ? 'Cargando siguiente laberinto'
        : level.hasEnemy
        ? 'La entidad te esta siguiendo'
        : 'Inclina el telefono hacia la salida';
    final subtitle = finished
        ? 'Usa reiniciar juego para volver a empezar.'
        : sensorAvailable
        ? 'La esfera se mueve con el acelerometro. Tambien puedes arrastrar para probar.'
        : 'Sensor no disponible: arrastra la esfera para probar el mapa.';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: level.hasEnemy ? AppColors.error : AppColors.darkBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            finished
                ? Icons.emoji_events_rounded
                : level.hasEnemy
                ? Icons.warning_rounded
                : Icons.explore_rounded,
            color: finished
                ? AppColors.accent
                : level.hasEnemy
                ? AppColors.error
                : AppColors.primary,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MazePainter extends CustomPainter {
  final _MazeMap map;
  final Offset player;
  final Offset enemy;
  final bool showEnemy;
  final bool finished;

  const _MazePainter({
    required this.map,
    required this.player,
    required this.enemy,
    required this.showEnemy,
    required this.finished,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final side = min(size.width, size.height);
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    final cell = side / map.size;
    final board = origin & Size.square(side);

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF07180C), Color(0xFF102918)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(board);
    canvas.drawRRect(
      RRect.fromRectAndRadius(board, const Radius.circular(26)),
      bgPaint,
    );

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.primary.withValues(alpha: 0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(board.deflate(2), const Radius.circular(24)),
      glowPaint,
    );

    final wallPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.9)
      ..strokeWidth = map.size >= 19 ? 1.8 : 2.6
      ..strokeCap = StrokeCap.round;

    for (var y = 0; y < map.size; y++) {
      for (var x = 0; x < map.size; x++) {
        final mazeCell = map.cells[y][x];
        final left = origin.dx + x * cell;
        final top = origin.dy + y * cell;
        final right = left + cell;
        final bottom = top + cell;

        if (mazeCell.top) {
          canvas.drawLine(Offset(left, top), Offset(right, top), wallPaint);
        }
        if (mazeCell.right) {
          canvas.drawLine(Offset(right, top), Offset(right, bottom), wallPaint);
        }
        if (mazeCell.bottom) {
          canvas.drawLine(
            Offset(left, bottom),
            Offset(right, bottom),
            wallPaint,
          );
        }
        if (mazeCell.left) {
          canvas.drawLine(Offset(left, top), Offset(left, bottom), wallPaint);
        }
      }
    }

    _drawGoal(canvas, origin, cell);
    if (showEnemy) _drawEnemy(canvas, origin, cell);
    _drawPlayer(canvas, origin, cell);
    if (finished) _drawFinishedOverlay(canvas, board);
  }

  void _drawGoal(Canvas canvas, Offset origin, double cell) {
    final center = origin + Offset(map.goal.dx * cell, map.goal.dy * cell);
    final paint = Paint()..color = AppColors.accent;
    canvas.drawCircle(center, cell * 0.28, paint);
    canvas.drawCircle(
      center,
      cell * 0.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.accent.withValues(alpha: 0.55),
    );
  }

  void _drawPlayer(Canvas canvas, Offset origin, double cell) {
    final center = origin + Offset(player.dx * cell, player.dy * cell);
    final radius = cell * 0.24;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius * 1.65,
      Paint()..color = AppColors.secondary.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Colors.white, AppColors.secondary],
        ).createShader(rect),
    );
  }

  void _drawEnemy(Canvas canvas, Offset origin, double cell) {
    final center = origin + Offset(enemy.dx * cell, enemy.dy * cell);
    final radius = cell * 0.25;
    canvas.drawCircle(
      center,
      radius * 1.8,
      Paint()..color = AppColors.error.withValues(alpha: 0.2),
    );
    canvas.drawCircle(center, radius, Paint()..color = AppColors.error);
    canvas.drawCircle(
      center,
      radius * 0.42,
      Paint()..color = AppColors.darkBackground,
    );
  }

  void _drawFinishedOverlay(Canvas canvas, Rect board) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(board, const Radius.circular(26)),
      Paint()..color = Colors.black.withValues(alpha: 0.48),
    );
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'VICTORIA',
        style: TextStyle(
          color: AppColors.accent,
          fontWeight: FontWeight.w900,
          fontSize: 34,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: board.width);
    textPainter.paint(
      canvas,
      board.center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _MazePainter oldDelegate) {
    return oldDelegate.map != map ||
        oldDelegate.player != player ||
        oldDelegate.enemy != enemy ||
        oldDelegate.showEnemy != showEnemy ||
        oldDelegate.finished != finished;
  }
}

class _MazeLevel {
  final int number;
  final int size;
  final int seed;
  final double enemySpeed;
  final String title;

  const _MazeLevel({
    required this.number,
    required this.size,
    required this.seed,
    required this.enemySpeed,
    required this.title,
  });

  bool get hasEnemy => enemySpeed > 0;
}

class _MazeMap {
  final int size;
  final List<List<_MazeCell>> cells;
  final Offset start;
  final Offset goal;
  final Offset enemyStart;

  const _MazeMap({
    required this.size,
    required this.cells,
    required this.start,
    required this.goal,
    required this.enemyStart,
  });

  factory _MazeMap.generate(_MazeLevel level) {
    final size = level.size;
    final cells = List.generate(
      size,
      (_) => List.generate(size, (_) => _MazeCell()),
    );
    final visited = List.generate(size, (_) => List.filled(size, false));
    final random = Random(level.seed);
    final stack = <Point<int>>[const Point(0, 0)];
    visited[0][0] = true;

    while (stack.isNotEmpty) {
      final current = stack.last;
      final neighbors = <Point<int>>[
        Point(current.x, current.y - 1),
        Point(current.x + 1, current.y),
        Point(current.x, current.y + 1),
        Point(current.x - 1, current.y),
      ].where((point) {
        return point.x >= 0 &&
            point.y >= 0 &&
            point.x < size &&
            point.y < size &&
            !visited[point.y][point.x];
      }).toList()
        ..shuffle(random);

      if (neighbors.isEmpty) {
        stack.removeLast();
        continue;
      }

      final next = neighbors.first;
      _openWall(cells, current, next);
      visited[next.y][next.x] = true;
      stack.add(next);
    }

    final extraOpenings = max(1, size ~/ 4);
    for (var i = 0; i < extraOpenings && level.number < 5; i++) {
      final x = random.nextInt(size);
      final y = random.nextInt(size);
      final options = <Point<int>>[
        if (x + 1 < size) Point(x + 1, y),
        if (y + 1 < size) Point(x, y + 1),
      ];
      if (options.isNotEmpty) {
        _openWall(cells, Point(x, y), options[random.nextInt(options.length)]);
      }
    }

    return _MazeMap(
      size: size,
      cells: cells,
      start: const Offset(0.5, 0.5),
      goal: Offset(size - 0.5, size - 0.5),
      enemyStart: Offset(0.5, size - 0.5),
    );
  }

  static void _openWall(
    List<List<_MazeCell>> cells,
    Point<int> a,
    Point<int> b,
  ) {
    final current = cells[a.y][a.x];
    final next = cells[b.y][b.x];

    if (b.x == a.x + 1) {
      current.right = false;
      next.left = false;
    } else if (b.x == a.x - 1) {
      current.left = false;
      next.right = false;
    } else if (b.y == a.y + 1) {
      current.bottom = false;
      next.top = false;
    } else if (b.y == a.y - 1) {
      current.top = false;
      next.bottom = false;
    }
  }

  int colFor(double x) => x.floor().clamp(0, size - 1).toInt();

  int rowFor(double y) => y.floor().clamp(0, size - 1).toInt();

  Offset centerOf(Point<int> cell) => Offset(cell.x + 0.5, cell.y + 0.5);

  List<Point<int>> pathBetween(Offset from, Offset to) {
    final start = Point(colFor(from.dx), rowFor(from.dy));
    final target = Point(colFor(to.dx), rowFor(to.dy));
    if (start == target) return [start];

    final queue = <Point<int>>[start];
    final previous = <Point<int>, Point<int>?>{start: null};

    for (var index = 0; index < queue.length; index++) {
      final current = queue[index];
      if (current == target) break;

      for (final next in neighborsOf(current)) {
        if (previous.containsKey(next)) continue;
        previous[next] = current;
        queue.add(next);
      }
    }

    if (!previous.containsKey(target)) return [start];

    final path = <Point<int>>[];
    Point<int>? cursor = target;
    while (cursor != null) {
      path.add(cursor);
      cursor = previous[cursor];
    }
    return path.reversed.toList();
  }

  Iterable<Point<int>> neighborsOf(Point<int> point) sync* {
    final cell = cells[point.y][point.x];
    if (!cell.top && point.y > 0) yield Point(point.x, point.y - 1);
    if (!cell.right && point.x < size - 1) yield Point(point.x + 1, point.y);
    if (!cell.bottom && point.y < size - 1) yield Point(point.x, point.y + 1);
    if (!cell.left && point.x > 0) yield Point(point.x - 1, point.y);
  }
}

class _MazeCell {
  bool top = true;
  bool right = true;
  bool bottom = true;
  bool left = true;
}
