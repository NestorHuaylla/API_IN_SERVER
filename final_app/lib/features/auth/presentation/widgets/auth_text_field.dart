import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';

/// 📝 AuthTextField — Campo de texto reutilizable para pantallas de auth
///
/// Es un TextFormField estilizado con:
/// - Icono de prefijo
/// - Sufijo opcional (para toggle de contraseña)
/// - Validación integrada
/// - Estilos consistentes con el tema oscuro/claro
///
/// Ejemplo de uso:
/// ```dart
/// AuthTextField(
///   label: 'Correo electrónico',
///   hint: 'tu@email.com',
///   prefixIcon: Icons.email_outlined,
///   validator: Validators.email,
/// )
/// ```
class AuthTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const AuthTextField({
    super.key,
    required this.label,
    this.hint,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label encima del campo
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppSizes.sm),

        // Campo de texto
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
          style: TextStyle(
            fontSize: 15,
            color: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              prefixIcon,
              size: 20,
              color: AppColors.textHint,
            ),
            suffixIcon: suffixIcon,
            // Override del tema para hacer los campos más compactos en auth
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg,
              vertical: AppSizes.md + 2,
            ),
          ),
        ),
      ],
    );
  }
}
