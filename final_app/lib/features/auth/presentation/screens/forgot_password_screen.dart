import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_button.dart';

/// 🔑 ForgotPasswordScreen — Recuperar contraseña
///
/// Pantalla simple con:
/// - Icono grande animado
/// - Texto explicativo
/// - Campo de email
/// - Botón "Enviar enlace de recuperación"
/// - Feedback visual de éxito con SnackBar
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendReset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simular envío de email
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _emailSent = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Enlace enviado. Revisa tu bandeja de entrada.'),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.backgroundGradient : null,
          color: isDark ? null : AppColors.lightBackground,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xxl),
            child: Column(
              children: [
                const SizedBox(height: AppSizes.xxl),

                // ═══ Botón atrás ═══
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceVariant
                            : AppColors.lightSurfaceVariant,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.textPrimaryLight,
                        size: 20,
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 300.ms),

                const SizedBox(height: AppSizes.huge),

                // ═══ Icono animado ═══
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: AppSizes.animNormal,
                      child: _emailSent
                          ? const Icon(
                              Icons.mark_email_read_rounded,
                              key: ValueKey('sent'),
                              size: 44,
                              color: AppColors.success,
                            )
                          : const Icon(
                              Icons.lock_reset_rounded,
                              key: ValueKey('reset'),
                              size: 44,
                              color: AppColors.primary,
                            ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1.0, 1.0),
                      duration: 500.ms,
                      curve: Curves.easeOutBack,
                    ),

                const SizedBox(height: AppSizes.xxxl),

                // ═══ Título ═══
                Text(
                  AppStrings.resetPassword,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color:
                        isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
                  ),
                )
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.2, end: 0, duration: 400.ms),

                const SizedBox(height: AppSizes.md),

                // ═══ Descripción ═══
                Text(
                  _emailSent
                      ? 'Hemos enviado un enlace de recuperación a ${_emailController.text}. Revisa tu bandeja de entrada.'
                      : 'Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: AppSizes.xxxl),

                // ═══ Formulario ═══
                if (!_emailSent) ...[
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AuthTextField(
                          label: AppStrings.email,
                          hint: 'tu@email.com',
                          prefixIcon: Icons.email_outlined,
                          controller: _emailController,
                          validator: Validators.email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleSendReset(),
                        ),
                        const SizedBox(height: AppSizes.xxl),

                        AuthButton(
                          label: AppStrings.sendResetEmail,
                          onPressed: _isLoading ? null : _handleSendReset,
                          isLoading: _isLoading,
                          icon: Icons.send_rounded,
                        ),
                      ],
                    ),
                  )
                      .animate(delay: 400.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.2, end: 0, duration: 400.ms),
                ] else ...[
                  // Botón para volver al login
                  AuthButton(
                    label: 'Volver al inicio de sesión',
                    onPressed: () => context.pop(),
                    icon: Icons.arrow_back_rounded,
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.2, end: 0, duration: 400.ms),

                  const SizedBox(height: AppSizes.lg),

                  // Botón para reenviar
                  AuthButton(
                    label: 'Reenviar enlace',
                    isOutlined: true,
                    onPressed: () {
                      setState(() => _emailSent = false);
                    },
                    icon: Icons.refresh_rounded,
                  )
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 400.ms),
                ],

                const SizedBox(height: AppSizes.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
