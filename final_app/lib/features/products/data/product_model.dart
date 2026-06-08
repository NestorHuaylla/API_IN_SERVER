// 👟 Product — Modelo de datos de un producto (zapato)
//
// ¿QUÉ ES UN MODELO?
// Un modelo es una clase que representa la ESTRUCTURA de los datos.
// Define qué información tiene un producto: nombre, precio, marca, etc.
//
// Cada campo tiene un tipo (String, double, int) para que Dart
// pueda verificar que los datos son correctos en tiempo de compilación.
//
// Por ahora los datos son locales (hardcodeados). En una fase futura
// se cargarán desde Firestore/API.

class Product {
  final String id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final int stock;
  final String size;
  final String color;
  final String gender;
  final String supplier;
  final String imageEmoji; // Usamos emoji como placeholder de imagen
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.stock,
    required this.size,
    required this.color,
    required this.gender,
    required this.supplier,
    this.imageEmoji = '👟',
    required this.createdAt,
  });

  /// ¿Tiene stock bajo? (menos de 5 unidades)
  bool get isLowStock => stock < 5;

  /// ¿Está agotado?
  bool get isOutOfStock => stock == 0;

  /// Crear copia con cambios parciales
  Product copyWith({
    String? id,
    String? name,
    String? brand,
    String? description,
    double? price,
    int? stock,
    String? size,
    String? color,
    String? gender,
    String? supplier,
    String? imageEmoji,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      size: size ?? this.size,
      color: color ?? this.color,
      gender: gender ?? this.gender,
      supplier: supplier ?? this.supplier,
      imageEmoji: imageEmoji ?? this.imageEmoji,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
