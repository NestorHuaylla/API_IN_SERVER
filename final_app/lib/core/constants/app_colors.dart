import 'package:flutter/material.dart';

/// 🎨 AppColors — Todos los colores de la app centralizados aquí
///
/// ¿POR QUÉ ESTO ES IMPORTANTE?
/// En vez de escribir Color(0xFF1A1A2E) por toda la app,
/// escribes AppColors.primary. Si mañana quieres cambiar
/// el color de la marca, lo cambias aquí y se actualiza EN TODA la app.
class AppColors {
  AppColors._(); // No se puede instanciar

  // ══════════════════════════════════════════
  // COLORES PRINCIPALES DE LA MARCA
  // ══════════════════════════════════════════

  /// Color principal — Azul oscuro elegante
  static const Color primary = Color(0xFF32F06A);

  /// Color principal claro (para hover, selección)
  static const Color primaryLight = Color(0xFF83FF95);

  /// Color principal oscuro (para sombras, bordes activos)
  static const Color primaryDark = Color(0xFF00B84D);

  /// Color secundario — Cyan/turquesa moderno
  static const Color secondary = Color(0xFF00E5FF);

  /// Color de acento — Para elementos que necesitan destacar
  static const Color accent = Color(0xFFFFD43B);

  // ══════════════════════════════════════════
  // TEMA OSCURO (principal)
  // ══════════════════════════════════════════

  /// Fondo principal oscuro
  static const Color darkBackground = Color(0xFF06130A);

  /// Fondo de superficie (cards, dialogs)
  static const Color darkSurface = Color(0xFF0F1F14);

  /// Fondo de superficie elevada (cards encima de cards)
  static const Color darkSurfaceVariant = Color(0xFF18331F);

  /// Borde sutil para cards y divisores
  static const Color darkBorder = Color(0xFF285C35);

  // ══════════════════════════════════════════
  // TEMA CLARO
  // ══════════════════════════════════════════

  /// Fondo principal claro
  static const Color lightBackground = Color(0xFFEFFCF3);

  /// Fondo de superficie claro
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Fondo de superficie variante claro
  static const Color lightSurfaceVariant = Color(0xFFDFF7E6);

  /// Borde sutil claro
  static const Color lightBorder = Color(0xFFB7E7C2);

  // ══════════════════════════════════════════
  // TEXTO
  // ══════════════════════════════════════════

  /// Texto principal (títulos, contenido importante)
  static const Color textPrimary = Color(0xFFFFFFFF);

  /// Texto secundario (subtítulos, descripciones)
  static const Color textSecondary = Color(0xFFBCEBC6);

  /// Texto deshabilitado / hint
  static const Color textHint = Color(0xFF83A88D);

  /// Texto sobre color primario
  static const Color textOnPrimary = Color(0xFF06130A);

  /// Texto principal en tema claro
  static const Color textPrimaryLight = Color(0xFF102617);

  /// Texto secundario en tema claro
  static const Color textSecondaryLight = Color(0xFF3F6B4B);

  // ══════════════════════════════════════════
  // ESTADOS (éxito, error, advertencia, info)
  // ══════════════════════════════════════════

  /// Verde — éxito, stock OK, activo
  static const Color success = Color(0xFF00E676);

  /// Rojo — error, stock bajo, peligro
  static const Color error = Color(0xFFFF5252);

  /// Amarillo — advertencia, stock medio
  static const Color warning = Color(0xFFFFD740);

  /// Azul — información, tips
  static const Color info = Color(0xFF00E5FF);

  // ══════════════════════════════════════════
  // GRADIENTES
  // ══════════════════════════════════════════

  /// Gradiente principal (para botones, headers)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente de fondo (para fondos de pantalla)
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [darkBackground, Color(0xFF0B2114)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Gradiente de card (efecto glassmorphism sutil)
  static const LinearGradient cardGradient = LinearGradient(
    colors: [
      Color(0x1AFFFFFF), // blanco 10% opacidad
      Color(0x0DFFFFFF), // blanco 5% opacidad
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente para el juego de sensores
  static const LinearGradient gameGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ══════════════════════════════════════════
  // COLORES DE ROLES
  // ══════════════════════════════════════════

  /// Admin — Rojo/morado
  static const Color roleAdmin = Color(0xFFFF4FA3);

  /// Empleado — Amarillo
  static const Color roleEmployee = Color(0xFFFFD740);

  /// Proveedor — Verde
  static const Color roleSupplier = primary;
}
