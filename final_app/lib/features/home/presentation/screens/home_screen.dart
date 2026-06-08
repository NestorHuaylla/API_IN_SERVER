import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/user_greeting.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../products/data/product_model.dart';
import '../../../products/providers/products_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final products = state.products;
    final totalStock = products.fold<int>(0, (sum, item) => sum + item.stock);
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 108),
          children: [
            _TopGreeting(isDark: isDark),
            const SizedBox(height: 26),
            _SearchPill(
              label: 'Gestiona la Tienda',
              trailing: Icons.account_circle_outlined,
              isDark: isDark,
              onMenuTap: () => _showAccountPanel(
                context: context,
                ref: ref,
                authState: authState,
                productsCount: products.length,
                totalStock: totalStock,
              ),
            ),
            const SizedBox(height: 74),
            Row(
              children: [
                Expanded(
                  child: _SummaryBox(
                    title: 'Productos',
                    value: products.length.toString(),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _SummaryBox(
                    title: 'Stock total',
                    value: totalStock.toString(),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),
            _WideMetricBar(
              title: 'Stock bajo',
              value: '${state.lowStockCount} productos',
              color: AppColors.warning,
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            _WideMetricBar(
              title: 'Inventario activo',
              value: '${products.where((p) => p.stock > 0).length} en venta',
              color: AppColors.success,
              isDark: isDark,
            ),
            const SizedBox(height: 28),
            _ActionStrip(
              onAdd: () => context.push(AppRouter.addProduct),
              onModify: () => context.go(AppRouter.products),
              onDelete: () => context.go(AppRouter.products),
            ),
            const SizedBox(height: 22),
            ...products
                .take(3)
                .map(
                  (product) => _CompactProductRow(
                    product: product,
                    isDark: isDark,
                    onEdit: () => context.push(
                      '${AppRouter.addProduct}?editId=${product.id}',
                    ),
                    onDelete: () => _confirmDelete(context, ref, product),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Borrar producto'),
        content: Text('Quieres borrar "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    ref.read(productsProvider.notifier).deleteProduct(product.id);
  }
}

void _showAccountPanel({
  required BuildContext context,
  required WidgetRef ref,
  required AuthState authState,
  required int productsCount,
  required int totalStock,
}) {
  final displayName = _panelName(authState);
  final email = authState.userEmail ?? 'Correo no registrado';

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        displayName.characters.first.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.textOnPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.58),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _PanelStat(
                      label: 'Productos',
                      value: '$productsCount',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PanelStat(
                      label: 'Stock total',
                      value: '$totalStock',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _PanelAction(
                icon: Icons.lock_reset_rounded,
                label: 'Cambiar contrasena',
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRouter.forgotPassword);
                },
              ),
              _PanelAction(
                icon: Icons.logout_rounded,
                label: 'Cerrar sesion',
                danger: true,
                onTap: () {
                  Navigator.of(context).pop();
                  ref.read(authProvider.notifier).logout();
                  context.go(AppRouter.login);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

String _panelName(AuthState authState) {
  final name = authState.userName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final email = authState.userEmail?.trim();
  if (email != null && email.isNotEmpty) return email.split('@').first;
  return 'Usuario';
}

class _PanelStat extends StatelessWidget {
  final String label;
  final String value;

  const _PanelStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.56),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool danger;
  final VoidCallback onTap;

  const _PanelAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopGreeting extends StatelessWidget {
  final bool isDark;

  const _TopGreeting({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: UserGreeting(color: Colors.white)),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class _SearchPill extends StatelessWidget {
  final String label;
  final IconData trailing;
  final bool isDark;
  final VoidCallback onMenuTap;

  const _SearchPill({
    required this.label,
    required this.trailing,
    required this.isDark,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Abrir panel de usuario',
            onPressed: onMenuTap,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: const Icon(
              Icons.menu_rounded,
              color: AppColors.textOnPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textOnPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(trailing, color: AppColors.textOnPrimary, size: 22),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String title;
  final String value;
  final bool isDark;

  const _SummaryBox({
    required this.title,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 146,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.56),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _WideMetricBar extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final bool isDark;

  const _WideMetricBar({
    required this.title,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.56)),
          ),
        ],
      ),
    );
  }
}

class _ActionStrip extends StatelessWidget {
  final VoidCallback onAdd;
  final VoidCallback onModify;
  final VoidCallback onDelete;

  const _ActionStrip({
    required this.onAdd,
    required this.onModify,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.add_rounded,
            label: 'Añadir',
            onTap: onAdd,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            icon: Icons.edit_outlined,
            label: 'Modificar',
            onTap: onModify,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            icon: Icons.delete_outline_rounded,
            label: 'Borrar',
            onTap: onDelete,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.textOnPrimary, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactProductRow extends StatelessWidget {
  final Product product;
  final bool isDark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CompactProductRow({
    required this.product,
    required this.isDark,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(product.imageEmoji, style: const TextStyle(fontSize: 25)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 19),
            color: isDark ? Colors.white : Colors.black,
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            color: AppColors.error,
          ),
        ],
      ),
    );
  }
}
