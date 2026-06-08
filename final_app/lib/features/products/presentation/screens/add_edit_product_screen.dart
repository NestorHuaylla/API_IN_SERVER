import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../features/auth/presentation/widgets/auth_text_field.dart';
import '../../../../features/auth/presentation/widgets/auth_button.dart';
import '../../data/product_model.dart';
import '../../providers/products_provider.dart';

/// ➕ AddEditProductScreen — Agregar o Editar producto
///
/// Si recibe un [editId], carga el producto existente para editarlo.
/// Si no, muestra un formulario vacío para agregar uno nuevo.
///
/// Campos:
/// - Nombre, marca, descripción
/// - Precio, stock
/// - Talla, color, género, proveedor
/// - Selector de emoji (como placeholder de imagen)
class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? editId;

  const AddEditProductScreen({super.key, this.editId});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _sizeController;
  late final TextEditingController _colorController;
  late final TextEditingController _supplierController;

  String _selectedGender = 'Unisex';
  String _selectedEmoji = '👟';
  bool _isLoading = false;

  bool get _isEditing => widget.editId != null;

  // Emojis disponibles para seleccionar
  static const List<String> _availableEmojis = [
    '👟', '🏃', '⭐', '🛹', '👠', '🐆', '🏅', '🔴', '💨', '🏀',
    '👞', '🥾', '👡', '🩴', '🧦',
  ];

  static const List<String> _genderOptions = [
    'Hombre',
    'Mujer',
    'Unisex',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _brandController = TextEditingController();
    _descriptionController = TextEditingController();
    _priceController = TextEditingController();
    _stockController = TextEditingController();
    _sizeController = TextEditingController();
    _colorController = TextEditingController();
    _supplierController = TextEditingController();

    // Si estamos editando, cargar los datos del producto
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final product =
            ref.read(productsProvider.notifier).getProductById(widget.editId!);
        if (product != null) {
          _nameController.text = product.name;
          _brandController.text = product.brand;
          _descriptionController.text = product.description;
          _priceController.text = product.price.toStringAsFixed(2);
          _stockController.text = product.stock.toString();
          _sizeController.text = product.size;
          _colorController.text = product.color;
          _supplierController.text = product.supplier;
          setState(() {
            _selectedGender = product.gender;
            _selectedEmoji = product.imageEmoji;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _sizeController.dispose();
    _colorController.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simular delay
    await Future.delayed(const Duration(milliseconds: 500));

    final product = Product(
      id: _isEditing ? widget.editId! : 'p${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      brand: _brandController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      size: _sizeController.text.trim(),
      color: _colorController.text.trim(),
      gender: _selectedGender,
      supplier: _supplierController.text.trim(),
      imageEmoji: _selectedEmoji,
      createdAt: _isEditing
          ? ref
                  .read(productsProvider.notifier)
                  .getProductById(widget.editId!)
                  ?.createdAt ??
              DateTime.now()
          : DateTime.now(),
    );

    if (_isEditing) {
      ref.read(productsProvider.notifier).updateProduct(product);
    } else {
      ref.read(productsProvider.notifier).addProduct(product);
    }

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(_isEditing ? 'Producto actualizado' : 'Producto agregado'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
      ),
    );

    context.pop();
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
          child: Column(
            children: [
              // ═══ Header ═══
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.lg,
                  vertical: AppSizes.sm,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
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
                    const SizedBox(width: AppSizes.lg),
                    Text(
                      _isEditing
                          ? AppStrings.editProduct
                          : AppStrings.addProduct,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms),

              // ═══ Formulario ═══
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.xxl),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Selector de emoji
                        _buildEmojiSelector(isDark),
                        const SizedBox(height: AppSizes.xxl),

                        // Nombre y marca
                        AuthTextField(
                          label: AppStrings.productName,
                          hint: 'Ej: Air Max 90',
                          prefixIcon: Icons.shopping_bag_outlined,
                          controller: _nameController,
                          validator: (v) =>
                              Validators.required(v, 'El nombre'),
                        )
                            .animate(delay: 100.ms)
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.05, end: 0, duration: 300.ms),

                        const SizedBox(height: AppSizes.lg),

                        AuthTextField(
                          label: AppStrings.brand,
                          hint: 'Ej: Nike',
                          prefixIcon: Icons.branding_watermark_outlined,
                          controller: _brandController,
                          validator: (v) =>
                              Validators.required(v, 'La marca'),
                        )
                            .animate(delay: 150.ms)
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.05, end: 0, duration: 300.ms),

                        const SizedBox(height: AppSizes.lg),

                        // Descripción (multi-line)
                        _buildDescriptionField(isDark),

                        const SizedBox(height: AppSizes.lg),

                        // Precio y stock en una fila
                        Row(
                          children: [
                            Expanded(
                              child: AuthTextField(
                                label: AppStrings.productPrice,
                                hint: '99.99',
                                prefixIcon: Icons.attach_money_rounded,
                                controller: _priceController,
                                validator: Validators.price,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                              ),
                            ),
                            const SizedBox(width: AppSizes.md),
                            Expanded(
                              child: AuthTextField(
                                label: AppStrings.productStock,
                                hint: '0',
                                prefixIcon: Icons.inventory_outlined,
                                controller: _stockController,
                                validator: Validators.stock,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        )
                            .animate(delay: 250.ms)
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.05, end: 0, duration: 300.ms),

                        const SizedBox(height: AppSizes.lg),

                        // Talla y color
                        Row(
                          children: [
                            Expanded(
                              child: AuthTextField(
                                label: AppStrings.size,
                                hint: '27',
                                prefixIcon: Icons.straighten_rounded,
                                controller: _sizeController,
                                validator: (v) =>
                                    Validators.required(v, 'La talla'),
                              ),
                            ),
                            const SizedBox(width: AppSizes.md),
                            Expanded(
                              child: AuthTextField(
                                label: AppStrings.color,
                                hint: 'Negro/Blanco',
                                prefixIcon: Icons.palette_outlined,
                                controller: _colorController,
                                validator: (v) =>
                                    Validators.required(v, 'El color'),
                              ),
                            ),
                          ],
                        )
                            .animate(delay: 300.ms)
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.05, end: 0, duration: 300.ms),

                        const SizedBox(height: AppSizes.lg),

                        // Género
                        _buildGenderSelector(isDark),

                        const SizedBox(height: AppSizes.lg),

                        // Proveedor
                        AuthTextField(
                          label: AppStrings.supplier,
                          hint: 'Ej: Nike Inc.',
                          prefixIcon: Icons.local_shipping_outlined,
                          controller: _supplierController,
                          validator: (v) =>
                              Validators.required(v, 'El proveedor'),
                          textInputAction: TextInputAction.done,
                        )
                            .animate(delay: 400.ms)
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.05, end: 0, duration: 300.ms),

                        const SizedBox(height: AppSizes.xxxl),

                        // Botón guardar
                        AuthButton(
                          label: _isEditing ? 'Guardar Cambios' : 'Agregar Producto',
                          onPressed: _isLoading ? null : _handleSave,
                          isLoading: _isLoading,
                          icon: _isEditing
                              ? Icons.save_rounded
                              : Icons.add_rounded,
                        )
                            .animate(delay: 500.ms)
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: 0.2, end: 0, duration: 400.ms),

                        const SizedBox(height: AppSizes.xxl),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Selector de emoji
  Widget _buildEmojiSelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Icono del producto',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        Container(
          padding: const EdgeInsets.all(AppSizes.md),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.lightSurfaceVariant,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Column(
            children: [
              // Emoji seleccionado grande
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Center(
                  child: Text(
                    _selectedEmoji,
                    style: const TextStyle(fontSize: 36),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.md),
              // Grid de emojis
              Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                alignment: WrapAlignment.center,
                children: _availableEmojis.map((emoji) {
                  final isSelected = _selectedEmoji == emoji;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedEmoji = emoji),
                    child: AnimatedContainer(
                      duration: AppSizes.animFast,
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusSm),
                        border: isSelected
                            ? Border.all(color: AppColors.primary, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.1, end: 0, duration: 400.ms);
  }

  /// Campo de descripción multi-línea
  Widget _buildDescriptionField(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.productDescription,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          validator: (v) => Validators.required(v, 'La descripción'),
          style: TextStyle(
            fontSize: 15,
            color: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
          ),
          decoration: const InputDecoration(
            hintText: 'Describe el producto...',
            contentPadding: EdgeInsets.all(AppSizes.lg),
          ),
        ),
      ],
    )
        .animate(delay: 200.ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.05, end: 0, duration: 300.ms);
  }

  /// Selector de género
  Widget _buildGenderSelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.gender,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        Row(
          children: _genderOptions.map((gender) {
            final isSelected = _selectedGender == gender;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: gender != _genderOptions.last ? AppSizes.sm : 0,
                ),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedGender = gender),
                  child: AnimatedContainer(
                    duration: AppSizes.animFast,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        gender,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? AppColors.textOnPrimary
                              : isDark
                                  ? AppColors.textSecondary
                                  : AppColors.textSecondaryLight,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    )
        .animate(delay: 350.ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.05, end: 0, duration: 300.ms);
  }
}
