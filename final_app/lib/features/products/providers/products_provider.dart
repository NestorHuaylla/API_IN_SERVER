import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/product_model.dart';

/// 📦 ProductsProvider — Estado y datos de productos con Riverpod
///
/// Maneja:
/// - Lista de productos (simulados por ahora)
/// - Filtros activos (marca, género, búsqueda)
/// - CRUD: agregar, editar, eliminar productos
///
/// Usa StateNotifier para manejar la lista de forma reactiva.
/// Cualquier widget que haga ref.watch(productsProvider)
/// se reconstruye automáticamente al cambiar los productos.

/// Estado completo de productos
class ProductsState {
  final List<Product> products;
  final String searchQuery;
  final String? selectedBrand;
  final String? selectedGender;
  final bool isLoading;

  const ProductsState({
    this.products = const [],
    this.searchQuery = '',
    this.selectedBrand,
    this.selectedGender,
    this.isLoading = false,
  });

  /// Productos filtrados según búsqueda y filtros activos
  List<Product> get filteredProducts {
    return products.where((product) {
      // Filtro de búsqueda
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final matchesSearch = product.name.toLowerCase().contains(query) ||
            product.brand.toLowerCase().contains(query) ||
            product.color.toLowerCase().contains(query);
        if (!matchesSearch) return false;
      }

      // Filtro de marca
      if (selectedBrand != null && product.brand != selectedBrand) {
        return false;
      }

      // Filtro de género
      if (selectedGender != null && product.gender != selectedGender) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Marcas únicas disponibles (para los chips de filtro)
  List<String> get availableBrands {
    return products.map((p) => p.brand).toSet().toList()..sort();
  }

  /// Géneros únicos disponibles
  List<String> get availableGenders {
    return products.map((p) => p.gender).toSet().toList()..sort();
  }

  /// Cantidad de productos con stock bajo
  int get lowStockCount => products.where((p) => p.isLowStock).length;

  ProductsState copyWith({
    List<Product>? products,
    String? searchQuery,
    String? selectedBrand,
    String? selectedGender,
    bool? isLoading,
    bool clearBrand = false,
    bool clearGender = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedBrand: clearBrand ? null : (selectedBrand ?? this.selectedBrand),
      selectedGender:
          clearGender ? null : (selectedGender ?? this.selectedGender),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Notifier para manejar la lógica de productos
class ProductsNotifier extends StateNotifier<ProductsState> {
  ProductsNotifier() : super(const ProductsState()) {
    _loadProducts();
  }

  /// Cargar productos simulados
  Future<void> _loadProducts() async {
    state = state.copyWith(isLoading: true);

    // Simular delay de carga
    await Future.delayed(const Duration(milliseconds: 800));

    state = state.copyWith(
      products: _mockProducts,
      isLoading: false,
    );
  }

  /// Buscar productos
  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Filtrar por marca
  void filterByBrand(String? brand) {
    if (brand == state.selectedBrand) {
      state = state.copyWith(clearBrand: true);
    } else {
      state = state.copyWith(selectedBrand: brand);
    }
  }

  /// Filtrar por género
  void filterByGender(String? gender) {
    if (gender == state.selectedGender) {
      state = state.copyWith(clearGender: true);
    } else {
      state = state.copyWith(selectedGender: gender);
    }
  }

  /// Limpiar todos los filtros
  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      clearBrand: true,
      clearGender: true,
    );
  }

  /// Agregar producto
  void addProduct(Product product) {
    state = state.copyWith(
      products: [...state.products, product],
    );
  }

  /// Editar producto
  void updateProduct(Product updated) {
    state = state.copyWith(
      products: state.products
          .map((p) => p.id == updated.id ? updated : p)
          .toList(),
    );
  }

  /// Eliminar producto
  void deleteProduct(String id) {
    state = state.copyWith(
      products: state.products.where((p) => p.id != id).toList(),
    );
  }

  /// Buscar producto por ID
  Product? getProductById(String id) {
    try {
      return state.products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

/// Provider global de productos
final productsProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
  return ProductsNotifier();
});

// ══════════════════════════════════════════
// DATOS SIMULADOS
// ══════════════════════════════════════════

final List<Product> _mockProducts = [
  Product(
    id: 'p001',
    name: 'Air Max 90',
    brand: 'Nike',
    description:
        'Zapatillas clásicas con amortiguación Air visible. Perfectas para uso diario con un estilo retro inconfundible. Parte superior de cuero y malla para mayor transpirabilidad.',
    price: 129.99,
    stock: 24,
    size: '28',
    color: 'Blanco/Rojo',
    gender: 'Unisex',
    supplier: 'Nike Inc.',
    imageEmoji: '👟',
    createdAt: DateTime(2026, 5, 1),
  ),
  Product(
    id: 'p002',
    name: 'Ultraboost 22',
    brand: 'Adidas',
    description:
        'Máxima amortiguación con tecnología Boost. Diseñadas para corredores que buscan comodidad en cada kilómetro. Upper de Primeknit que se adapta como un calcetín.',
    price: 159.99,
    stock: 18,
    size: '27',
    color: 'Negro',
    gender: 'Hombre',
    supplier: 'Adidas AG',
    imageEmoji: '🏃',
    createdAt: DateTime(2026, 5, 3),
  ),
  Product(
    id: 'p003',
    name: 'Chuck Taylor All Star',
    brand: 'Converse',
    description:
        'El ícono del streetwear. Lona de alta calidad con la estrella clásica en el tobillo. Suela de goma vulcanizada para durabilidad.',
    price: 64.99,
    stock: 35,
    size: '26',
    color: 'Negro',
    gender: 'Unisex',
    supplier: 'Converse Inc.',
    imageEmoji: '⭐',
    createdAt: DateTime(2026, 5, 5),
  ),
  Product(
    id: 'p004',
    name: 'Old Skool',
    brand: 'Vans',
    description:
        'La silueta más reconocible de Vans con la icónica franja lateral. Construcción de lona y gamuza resistente para skate y uso casual.',
    price: 74.99,
    stock: 3,
    size: '27',
    color: 'Negro/Blanco',
    gender: 'Unisex',
    supplier: 'VF Corporation',
    imageEmoji: '🛹',
    createdAt: DateTime(2026, 5, 7),
  ),
  Product(
    id: 'p005',
    name: 'Classic Leather',
    brand: 'Reebok',
    description:
        'Elegancia clásica con cuero suave y entresuela EVA para amortiguación ligera. Un diseño atemporal perfecto para cualquier ocasión.',
    price: 84.99,
    stock: 12,
    size: '28',
    color: 'Blanco',
    gender: 'Mujer',
    supplier: 'Reebok Int.',
    imageEmoji: '👠',
    createdAt: DateTime(2026, 5, 10),
  ),
  Product(
    id: 'p006',
    name: 'RS-X³',
    brand: 'Puma',
    description:
        'Diseño futurista con tecnología Running System. Silueta chunky con combinación de materiales premium y colores vibrantes.',
    price: 109.99,
    stock: 7,
    size: '29',
    color: 'Blanco/Azul',
    gender: 'Hombre',
    supplier: 'Puma SE',
    imageEmoji: '🐆',
    createdAt: DateTime(2026, 5, 12),
  ),
  Product(
    id: 'p007',
    name: 'Gel-Kayano 29',
    brand: 'Asics',
    description:
        'Máxima estabilidad y soporte para pronadores. Tecnología FlyteFoam y sistema de amortiguación GEL en talón y antepié.',
    price: 149.99,
    stock: 0,
    size: '27',
    color: 'Azul/Negro',
    gender: 'Hombre',
    supplier: 'ASICS Corp.',
    imageEmoji: '🏅',
    createdAt: DateTime(2026, 5, 14),
  ),
  Product(
    id: 'p008',
    name: 'Suede Classic',
    brand: 'Puma',
    description:
        'Un clásico desde 1968. Gamuza premium con la formstrip icónica de Puma. Estilo urbano intemporal.',
    price: 79.99,
    stock: 2,
    size: '26',
    color: 'Rojo/Blanco',
    gender: 'Unisex',
    supplier: 'Puma SE',
    imageEmoji: '🔴',
    createdAt: DateTime(2026, 5, 16),
  ),
  Product(
    id: 'p009',
    name: 'Zoom Pegasus 40',
    brand: 'Nike',
    description:
        'La zapatilla de running más popular de Nike. Zoom Air en el antepié para impulso reactivo. Malla transpirable con ajuste seguro.',
    price: 119.99,
    stock: 15,
    size: '28',
    color: 'Verde/Negro',
    gender: 'Mujer',
    supplier: 'Nike Inc.',
    imageEmoji: '💨',
    createdAt: DateTime(2026, 5, 18),
  ),
  Product(
    id: 'p010',
    name: 'Forum Low',
    brand: 'Adidas',
    description:
        'Inspiradas en el basketball de los 80. Cuero premium con la correa de tobillo icónica. Estilo retro que nunca pasa de moda.',
    price: 99.99,
    stock: 9,
    size: '27',
    color: 'Blanco/Azul',
    gender: 'Unisex',
    supplier: 'Adidas AG',
    imageEmoji: '🏀',
    createdAt: DateTime(2026, 5, 20),
  ),
];
