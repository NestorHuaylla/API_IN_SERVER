import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// ✏️ AppTextStyles — Estilos de texto predefinidos
///
/// Usamos Google Fonts "Inter" — una fuente moderna, limpia y profesional.
/// Cada estilo tiene su versión para tema claro y oscuro.
class AppTextStyles {
  AppTextStyles._();

  /// Fuente base de la app
  static String? get _fontFamily => GoogleFonts.inter().fontFamily;

  // ══════════════════════════════════════════
  // HEADINGS (títulos)
  // ══════════════════════════════════════════

  /// Título grande — para pantallas principales (28px, bold)
  static TextStyle h1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  /// Título mediano — para secciones (22px, semibold)
  static TextStyle h2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  /// Título pequeño — para cards, subtítulos (18px, semibold)
  static TextStyle h3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // ══════════════════════════════════════════
  // BODY (contenido)
  // ══════════════════════════════════════════

  /// Texto grande — para contenido principal (16px)
  static TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  /// Texto normal — para contenido general (14px)
  static TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  /// Texto pequeño — para etiquetas, metadata (12px)
  static TextStyle bodySmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
    height: 1.4,
  );

  // ══════════════════════════════════════════
  // LABELS (etiquetas, botones)
  // ══════════════════════════════════════════

  /// Texto de botón (14px, semibold, uppercase-like)
  static TextStyle button = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnPrimary,
    letterSpacing: 0.5,
    height: 1.2,
  );

  /// Etiqueta — para chips, badges, tabs (12px, medium)
  static TextStyle label = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.3,
    height: 1.2,
  );

  /// Caption — texto muy pequeño (10px)
  static TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
    height: 1.3,
  );

  // ══════════════════════════════════════════
  // NÚMEROS (precios, estadísticas)
  // ══════════════════════════════════════════

  /// Número grande — para precios, estadísticas destacadas (32px)
  static TextStyle numberLarge = TextStyle(
    fontFamily: GoogleFonts.spaceMono().fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -1,
  );

  /// Número mediano — para cantidades de stock (20px)
  static TextStyle numberMedium = TextStyle(
    fontFamily: GoogleFonts.spaceMono().fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}
