/// 📐 AppSizes — Todos los tamaños y espaciados centralizados
///
/// Usamos un sistema de 4pt/8pt grid. Esto significa que todos
/// los espaciados son múltiplos de 4 u 8. ¿Por qué? Porque
/// los diseños se ven más limpios y consistentes cuando los
/// espacios siguen un patrón regular.
class AppSizes {
  AppSizes._();

  // ══════════════════════════════════════════
  // ESPACIADOS (padding, margin)
  // ══════════════════════════════════════════

  /// Extra pequeño — 4px (separación mínima entre elementos)
  static const double xs = 4.0;

  /// Pequeño — 8px (padding interno de chips, badges)
  static const double sm = 8.0;

  /// Medio — 12px (padding de campos de texto)
  static const double md = 12.0;

  /// Normal — 16px (padding estándar de cards, listas)
  static const double lg = 16.0;

  /// Grande — 20px
  static const double xl = 20.0;

  /// Extra grande — 24px (padding de pantallas)
  static const double xxl = 24.0;

  /// Enorme — 32px (separación entre secciones)
  static const double xxxl = 32.0;

  /// Máximo — 48px (espaciado de hero sections)
  static const double huge = 48.0;

  // ══════════════════════════════════════════
  // BORDES REDONDEADOS
  // ══════════════════════════════════════════

  /// Borde sutil — 8px (botones, inputs)
  static const double radiusSm = 8.0;

  /// Borde normal — 12px (cards)
  static const double radiusMd = 12.0;

  /// Borde grande — 16px (cards grandes, dialogs)
  static const double radiusLg = 16.0;

  /// Borde extra grande — 20px (bottom sheets)
  static const double radiusXl = 20.0;

  /// Borde circular — 999px (avatares, chips)
  static const double radiusFull = 999.0;

  // ══════════════════════════════════════════
  // ICONOS
  // ══════════════════════════════════════════

  /// Icono pequeño — 16px
  static const double iconSm = 16.0;

  /// Icono normal — 24px
  static const double iconMd = 24.0;

  /// Icono grande — 32px
  static const double iconLg = 32.0;

  /// Icono extra grande — 48px
  static const double iconXl = 48.0;

  // ══════════════════════════════════════════
  // COMPONENTES
  // ══════════════════════════════════════════

  /// Altura de AppBar
  static const double appBarHeight = 60.0;

  /// Altura de Bottom Navigation Bar
  static const double bottomNavHeight = 70.0;

  /// Altura de botón primario
  static const double buttonHeight = 52.0;

  /// Altura de campo de texto
  static const double inputHeight = 52.0;

  /// Tamaño de avatar pequeño
  static const double avatarSm = 36.0;

  /// Tamaño de avatar medio
  static const double avatarMd = 48.0;

  /// Tamaño de avatar grande
  static const double avatarLg = 72.0;

  /// Ancho máximo de contenido (para tablets/web)
  static const double maxContentWidth = 600.0;

  // ══════════════════════════════════════════
  // ANIMACIONES (duración en milisegundos)
  // ══════════════════════════════════════════

  /// Animación rápida — 200ms (hover, tap feedback)
  static const Duration animFast = Duration(milliseconds: 200);

  /// Animación normal — 300ms (transiciones de pantalla)
  static const Duration animNormal = Duration(milliseconds: 300);

  /// Animación lenta — 500ms (entradas de elementos)
  static const Duration animSlow = Duration(milliseconds: 500);

  /// Animación muy lenta — 800ms (splash, onboarding)
  static const Duration animVerySlow = Duration(milliseconds: 800);
}
