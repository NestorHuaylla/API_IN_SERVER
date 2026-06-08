import 'package:flutter/material.dart';

/// 🔧 Extensions — Funciones extra para tipos existentes
///
/// ¿QUÉ ES UN EXTENSION?
/// Un extension agrega métodos nuevos a clases que ya existen.
/// En vez de crear funciones sueltas, "extiendes" String, BuildContext, etc.
/// para tener funciones más limpias y encadenables.
///
/// Ejemplo sin extension: formatCurrency(precio) → "\$159.99"
/// Ejemplo con extension: precio.toCurrency() → "\$159.99"

/// Extensions para BuildContext
/// Acceso rápido al tema, tamaño de pantalla, y navegación
extension ContextExtensions on BuildContext {
  /// Acceso rápido al tema actual
  ThemeData get theme => Theme.of(this);

  /// Acceso rápido al color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Acceso rápido al text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// ¿Es tema oscuro?
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Ancho de pantalla
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Alto de pantalla
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Padding superior (notch, status bar)
  double get topPadding => MediaQuery.paddingOf(this).top;

  /// Padding inferior (barra de navegación del sistema)
  double get bottomPadding => MediaQuery.paddingOf(this).bottom;

  /// ¿Es pantalla pequeña? (< 360px)
  bool get isSmallScreen => screenWidth < 360;

  /// ¿Es tablet? (> 600px)
  bool get isTablet => screenWidth > 600;

  /// Mostrar SnackBar rápido
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(this).colorScheme.error
            : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Mostrar SnackBar de éxito
  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// Extensions para String
extension StringExtensions on String {
  /// Capitalizar primera letra: "hola mundo" → "Hola mundo"
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizar cada palabra: "hola mundo" → "Hola Mundo"
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Truncar texto largo: "Texto muy largo..." 
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

/// Extensions para double (números)
extension NumberExtensions on double {
  /// Formatear como moneda: 159.99 → "\$159.99"
  String toCurrency() {
    return '\$${toStringAsFixed(2)}';
  }

  /// Formatear como porcentaje: 0.85 → "85%"
  String toPercent() {
    return '${(this * 100).toStringAsFixed(0)}%';
  }
}

/// Extensions para DateTime
extension DateTimeExtensions on DateTime {
  /// Formatear como "28 May 2026"
  String toFormattedDate() {
    const months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
    ];
    return '$day ${months[month - 1]} $year';
  }

  /// Formatear como "28 May 2026, 15:30"
  String toFormattedDateTime() {
    final time = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    return '${toFormattedDate()}, $time';
  }

  /// Tiempo relativo: "Hace 2 horas", "Hace 3 días"
  String toTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inSeconds < 60) return 'Ahora mismo';
    if (difference.inMinutes < 60) return 'Hace ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Hace ${difference.inHours}h';
    if (difference.inDays < 7) return 'Hace ${difference.inDays} días';
    if (difference.inDays < 30) return 'Hace ${difference.inDays ~/ 7} semanas';
    if (difference.inDays < 365) return 'Hace ${difference.inDays ~/ 30} meses';
    return 'Hace ${difference.inDays ~/ 365} años';
  }
}
