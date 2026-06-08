import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// ⏳ LoadingIndicator — Indicador de carga reutilizable
///
/// Se puede usar como pantalla completa o como widget dentro de otro.
/// Tiene un efecto de gradiente animado que se ve premium.
class LoadingIndicator extends StatelessWidget {
  final String? message;
  final bool fullScreen;

  const LoadingIndicator({
    super.key,
    this.message,
    this.fullScreen = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Indicador circular con gradiente
        SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.primary,
            ),
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
        ],
      ],
    );

    if (fullScreen) {
      return Center(child: content);
    }
    return content;
  }
}
