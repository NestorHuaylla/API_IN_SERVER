import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_button.dart';

/// 📝 RegisterScreen — Pantalla de registro
///
/// Formulario completo con:
/// - Nombre completo
/// - Email
/// - Teléfono
/// - Contraseña + confirmar contraseña
/// - Validaciones con la clase Validators
/// - Botón de registro con loading state
/// - Link para ir a Login
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;

    if (success) {
      context.go(AppRouter.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.status == AuthStatus.loading;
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

                // ═══ Header con botón atrás ═══
                _buildHeader(isDark)
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: -0.2, end: 0, duration: 500.ms),

                const SizedBox(height: AppSizes.xxxl),

                // ═══ Formulario ═══
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Nombre completo
                      AuthTextField(
                        label: AppStrings.fullName,
                        hint: 'Juan Pérez',
                        prefixIcon: Icons.person_outline_rounded,
                        controller: _nameController,
                        validator: Validators.name,
                        keyboardType: TextInputType.name,
                      )
                          .animate(delay: 100.ms)
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.1, end: 0, duration: 400.ms),

                      const SizedBox(height: AppSizes.lg),

                      // Email
                      AuthTextField(
                        label: AppStrings.email,
                        hint: 'tu@email.com',
                        prefixIcon: Icons.email_outlined,
                        controller: _emailController,
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                      )
                          .animate(delay: 200.ms)
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.1, end: 0, duration: 400.ms),

                      const SizedBox(height: AppSizes.lg),

                      // Teléfono
                      AuthTextField(
                        label: AppStrings.phone,
                        hint: '+503 7000-0000',
                        prefixIcon: Icons.phone_outlined,
                        controller: _phoneController,
                        validator: Validators.phone,
                        keyboardType: TextInputType.phone,
                      )
                          .animate(delay: 300.ms)
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.1, end: 0, duration: 400.ms),

                      const SizedBox(height: AppSizes.lg),

                      // Contraseña
                      AuthTextField(
                        label: AppStrings.password,
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        controller: _passwordController,
                        validator: Validators.password,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.textHint,
                          ),
                          onPressed: () {
                            setState(
                                () => _obscurePassword = !_obscurePassword);
                          },
                        ),
                      )
                          .animate(delay: 400.ms)
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.1, end: 0, duration: 400.ms),

                      const SizedBox(height: AppSizes.lg),

                      // Confirmar contraseña
                      AuthTextField(
                        label: AppStrings.confirmPassword,
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleRegister(),
                        validator: (value) => Validators.confirmPassword(
                          value,
                          _passwordController.text,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.textHint,
                          ),
                          onPressed: () {
                            setState(() => _obscureConfirmPassword =
                                !_obscureConfirmPassword);
                          },
                        ),
                      )
                          .animate(delay: 500.ms)
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.1, end: 0, duration: 400.ms),

                      const SizedBox(height: AppSizes.xxl),

                      // Botón Registrarse
                      AuthButton(
                        label: AppStrings.register,
                        onPressed: isLoading ? null : _handleRegister,
                        isLoading: isLoading,
                        icon: Icons.person_add_alt_1_rounded,
                      )
                          .animate(delay: 600.ms)
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.2, end: 0, duration: 400.ms),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.xxl),

                // ═══ Link a login ═══
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.hasAccount,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        AppStrings.login,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                )
                    .animate(delay: 700.ms)
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: AppSizes.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        // Botón atrás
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
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
                size: 20,
              ),
            ),
          ),
        ),

        const SizedBox(height: AppSizes.xxl),

        // Logo
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.person_add_alt_1_rounded,
            size: 28,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppSizes.lg),

        // Título
        const Text(
          'Crear cuenta',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.sm),

        // Subtítulo
        Text(
          'Completa tus datos para comenzar',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
