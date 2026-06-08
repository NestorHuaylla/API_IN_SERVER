import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/constants/app_strings.dart';

/// 📱 App — Widget raíz de la aplicación
///
/// ¿QUÉ HACE ESTE ARCHIVO?
/// Configura MaterialApp con:
/// - El tema visual (claro/oscuro)
/// - El sistema de rutas (GoRouter)
/// - El nombre de la app
///
/// ¿Por qué está separado de main.dart?
/// Porque main.dart solo tiene runApp() y configuraciones de sistema.
/// App.dart tiene la configuración visual y de navegación.
/// Esto mantiene cada archivo con UNA responsabilidad.

/// Provider para el tema (claro/oscuro)
/// Esto permite que cualquier widget cambie el tema desde cualquier lugar.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      // ═══ Metadata ═══
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false, // Quitar banner de debug
      // ═══ Tema ═══
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // ═══ Navegación ═══
      routerConfig: AppRouter.router,
    );
  }
}
