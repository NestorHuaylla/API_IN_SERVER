import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/user_greeting.dart';

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
          children: const [
            UserGreeting(color: AppColors.textPrimary),
            SizedBox(height: 18),
            _ArcadeHeader(),
            SizedBox(height: 18),
            _GameCard(
              route: AppRouter.levelGame,
              title: 'Equilibrio Neon',
              subtitle: 'Centra la bola y suma combos con el acelerometro.',
              icon: Icons.track_changes_rounded,
              accent: AppColors.primary,
              badge: 'Sensor',
            ),
            SizedBox(height: 14),
            _GameCard(
              route: AppRouter.diceGame,
              title: 'Dados Shake',
              subtitle: 'Sacude o toca para lanzar, guardar racha y total.',
              icon: Icons.casino_rounded,
              accent: AppColors.secondary,
              badge: 'Rapido',
            ),
            SizedBox(height: 14),
            _GameCard(
              route: AppRouter.mazeGame,
              title: 'Laberinto',
              subtitle:
                  'Inclina el celular, escapa por 5 mapas y evita la entidad.',
              icon: Icons.account_tree_rounded,
              accent: AppColors.accent,
              badge: '5 niveles',
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcadeHeader extends StatelessWidget {
  const _ArcadeHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(
            Icons.sports_esports_rounded,
            color: AppColors.textOnPrimary,
            size: 36,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zona Arcade',
                  style: TextStyle(
                    color: AppColors.textOnPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Elige tu reto neon y sube tu marcador.',
                  style: TextStyle(
                    color: AppColors.textOnPrimary,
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

class _GameCard extends StatelessWidget {
  final String route;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String badge;

  const _GameCard({
    required this.route,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withValues(alpha: 0.38)),
                ),
                child: Icon(icon, color: accent, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        _Badge(label: badge, color: accent),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
