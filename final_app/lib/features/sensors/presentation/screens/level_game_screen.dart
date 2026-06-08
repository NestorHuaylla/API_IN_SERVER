import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

import '../../../../core/constants/app_colors.dart';

class LevelGameScreen extends StatefulWidget {
  const LevelGameScreen({super.key});

  @override
  State<LevelGameScreen> createState() => _LevelGameScreenState();
}

class _LevelGameScreenState extends State<LevelGameScreen> {
  StreamSubscription<AccelerometerEvent>? _accelSubscription;

  double _x = 0;
  double _y = 0;
  int _score = 0;
  int _bestStreak = 0;
  int _currentStreak = 0;
  bool _isCentered = false;
  bool _sensorAvailable = true;

  @override
  void initState() {
    super.initState();
    _accelSubscription = accelerometerEventStream()
        .handleError((_) {
          if (mounted) setState(() => _sensorAvailable = false);
        })
        .listen((event) {
          if (!mounted) return;
          _updateTilt(event.x, event.y);
        });
  }

  void _updateTilt(double x, double y) {
    final centered = x.abs() < 0.45 && y.abs() < 0.45;

    setState(() {
      _x = x;
      _y = y;
      _isCentered = centered;
      if (centered) {
        _currentStreak += 1;
        _score += max(1, _currentStreak ~/ 8);
        _bestStreak = max(_bestStreak, _currentStreak);
      } else {
        _currentStreak = 0;
      }
    });

    if (centered && _currentStreak == 1) {
      _triggerVibration();
    }
  }

  void _resetGame() {
    setState(() {
      _x = 0;
      _y = 0;
      _score = 0;
      _bestStreak = 0;
      _currentStreak = 0;
      _isCentered = false;
    });
  }

  Future<void> _triggerVibration() async {
    try {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 90);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alignX = (_x / 5).clamp(-1.0, 1.0);
    final alignY = (_y / 5).clamp(-1.0, 1.0);
    final distance = sqrt(_x * _x + _y * _y).clamp(0.0, 5.0);
    final precision = ((1 - distance / 5) * 100).clamp(0, 100).round();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Equilibrio Neon'),
        actions: [
          IconButton(
            tooltip: 'Reiniciar',
            onPressed: _resetGame,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _StatsRow(score: _score, precision: precision, streak: _bestStreak),
            const SizedBox(height: 18),
            _LevelBoard(
              alignX: -alignX,
              alignY: alignY,
              isCentered: _isCentered,
            ),
            const SizedBox(height: 18),
            _StatusCard(
              isCentered: _isCentered,
              sensorAvailable: _sensorAvailable,
              x: _x,
              y: _y,
              currentStreak: _currentStreak,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int score;
  final int precision;
  final int streak;

  const _StatsRow({
    required this.score,
    required this.precision,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            label: 'Puntos',
            value: score.toString(),
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricCard(
            label: 'Precision',
            value: '$precision%',
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricCard(
            label: 'Racha',
            value: streak.toString(),
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelBoard extends StatelessWidget {
  final double alignX;
  final double alignY;
  final bool isCentered;

  const _LevelBoard({
    required this.alignX,
    required this.alignY,
    required this.isCentered,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isCentered ? AppColors.primary : AppColors.darkBorder,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isCentered ? AppColors.primary : AppColors.secondary)
                  .withValues(alpha: 0.18),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              painter: _BoardPainter(isCentered: isCentered),
              size: Size.infinite,
            ),
            AnimatedScale(
              scale: isCentered ? 1.12 : 1,
              duration: const Duration(milliseconds: 160),
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCentered
                        ? AppColors.primary
                        : AppColors.textHint.withValues(alpha: 0.65),
                    width: 3,
                  ),
                ),
              ),
            ),
            AnimatedAlign(
              alignment: Alignment(alignX, alignY),
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeOut,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isCentered ? AppColors.primary : AppColors.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.textPrimary, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (isCentered ? AppColors.primary : AppColors.secondary)
                              .withValues(alpha: 0.45),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final bool isCentered;

  const _BoardPainter({required this.isCentered});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    final gridPaint = Paint()
      ..color = AppColors.darkBorder.withValues(alpha: 0.75)
      ..strokeWidth = 1;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = (isCentered ? AppColors.primary : AppColors.textHint)
          .withValues(alpha: 0.38)
      ..strokeWidth = 1.6;

    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 4, ringPaint);
    }

    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      gridPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) {
    return oldDelegate.isCentered != isCentered;
  }
}

class _StatusCard extends StatelessWidget {
  final bool isCentered;
  final bool sensorAvailable;
  final double x;
  final double y;
  final int currentStreak;

  const _StatusCard({
    required this.isCentered,
    required this.sensorAvailable,
    required this.x,
    required this.y,
    required this.currentStreak,
  });

  @override
  Widget build(BuildContext context) {
    final title = isCentered
        ? 'Centro perfecto'
        : sensorAvailable
        ? 'Mueve suave para centrar'
        : 'Sensor no disponible';
    final subtitle = sensorAvailable
        ? 'X ${x.toStringAsFixed(1)}  ·  Y ${y.toStringAsFixed(1)}  ·  Combo $currentStreak'
        : 'El juego necesita acelerometro en el dispositivo.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCentered ? AppColors.primary : AppColors.darkBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCentered ? Icons.check_circle_rounded : Icons.sensors_rounded,
            color: isCentered ? AppColors.primary : AppColors.secondary,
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
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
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
