import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

import '../../../../core/constants/app_colors.dart';

class DiceGameScreen extends StatefulWidget {
  const DiceGameScreen({super.key});

  @override
  State<DiceGameScreen> createState() => _DiceGameScreenState();
}

class _DiceGameScreenState extends State<DiceGameScreen>
    with SingleTickerProviderStateMixin {
  static const double _shakeThreshold = 15.0;

  final _random = Random();
  final List<int> _history = [];
  StreamSubscription<UserAccelerometerEvent>? _accelSubscription;
  late final AnimationController _animationController;

  int _diceValue = 1;
  int _totalScore = 0;
  bool _isRolling = false;
  bool _sensorAvailable = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );

    _accelSubscription = userAccelerometerEventStream()
        .handleError((_) {
          if (mounted) setState(() => _sensorAvailable = false);
        })
        .listen((event) {
          if (!mounted) return;

          final acceleration = sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
          if (acceleration > _shakeThreshold && !_isRolling) {
            _rollDice();
          }
        });
  }

  Future<void> _rollDice() async {
    if (_isRolling) return;

    setState(() => _isRolling = true);
    _animationController.repeat();

    try {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 180);
      }
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 760));
    if (!mounted) return;

    final value = _random.nextInt(6) + 1;
    setState(() {
      _diceValue = value;
      _totalScore += value;
      _history.insert(0, value);
      if (_history.length > 6) _history.removeLast();
      _isRolling = false;
    });
    _animationController
      ..stop()
      ..reset();
  }

  void _resetGame() {
    if (_isRolling) return;
    setState(() {
      _diceValue = 1;
      _totalScore = 0;
      _history.clear();
    });
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final throwsCount = _history.length;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Dados Shake'),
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
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            _ScorePanel(totalScore: _totalScore, throwsCount: throwsCount),
            const SizedBox(height: 24),
            _DiceStage(
              diceValue: _diceValue,
              isRolling: _isRolling,
              animationController: _animationController,
              onRoll: _rollDice,
            ),
            const SizedBox(height: 22),
            _SensorHint(sensorAvailable: _sensorAvailable),
            const SizedBox(height: 18),
            _HistoryStrip(values: _history),
          ],
        ),
      ),
    );
  }

  static String _diceFace(int value) {
    return switch (value) {
      1 => '⚀',
      2 => '⚁',
      3 => '⚂',
      4 => '⚃',
      5 => '⚄',
      6 => '⚅',
      _ => '🎲',
    };
  }
}

class _ScorePanel extends StatelessWidget {
  final int totalScore;
  final int throwsCount;

  const _ScorePanel({required this.totalScore, required this.throwsCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Total',
            value: totalScore.toString(),
            icon: Icons.bolt_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Tiradas',
            value: throwsCount.toString(),
            icon: Icons.repeat_rounded,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiceStage extends StatelessWidget {
  final int diceValue;
  final bool isRolling;
  final AnimationController animationController;
  final VoidCallback onRoll;

  const _DiceStage({
    required this.diceValue,
    required this.isRolling,
    required this.animationController,
    required this.onRoll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.18),
            AppColors.secondary.withValues(alpha: 0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          RotationTransition(
            turns: isRolling
                ? animationController
                : const AlwaysStoppedAnimation(0),
            child: Container(
              width: 176,
              height: 176,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: AppColors.primary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.24),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Text(
                isRolling ? '🎲' : _DiceGameScreenState._diceFace(diceValue),
                style: const TextStyle(fontSize: 96),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: isRolling ? null : onRoll,
              icon: Icon(
                isRolling ? Icons.hourglass_top_rounded : Icons.casino_rounded,
              ),
              label: Text(isRolling ? 'Lanzando...' : 'Lanzar dado'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorHint extends StatelessWidget {
  final bool sensorAvailable;

  const _SensorHint({required this.sensorAvailable});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          Icon(
            sensorAvailable ? Icons.vibration_rounded : Icons.touch_app_rounded,
            color: sensorAvailable ? AppColors.primary : AppColors.warning,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              sensorAvailable
                  ? 'Sacude el telefono o usa el boton para jugar.'
                  : 'Sensor no disponible: el boton mantiene el juego activo.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryStrip extends StatelessWidget {
  final List<int> values;

  const _HistoryStrip({required this.values});

  @override
  Widget build(BuildContext context) {
    final visibleValues = values.isEmpty ? const [1, 2, 3, 4, 5, 6] : values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Historial',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: visibleValues.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final value = visibleValues[index];
              final active = values.isNotEmpty;
              return Container(
                width: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.darkSurfaceVariant
                      : AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.darkBorder,
                  ),
                ),
                child: Text(
                  _DiceGameScreenState._diceFace(value),
                  style: TextStyle(
                    fontSize: 28,
                    color: active ? AppColors.textPrimary : AppColors.textHint,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
