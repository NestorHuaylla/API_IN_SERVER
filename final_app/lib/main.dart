import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/constants/app_colors.dart';

/// 🚀 main.dart — Punto de entrada de la aplicación
///
/// Este archivo SOLO hace 3 cosas:
/// 1. Asegura que Flutter esté inicializado
/// 2. Configura la orientación y barras del sistema
/// 3. Ejecuta la app envuelta en ProviderScope (Riverpod)
///
/// ¿QUÉ ES ProviderScope?
/// ProviderScope es el "contenedor" de Riverpod. Envuelve toda la app
/// y permite que cualquier widget acceda a los providers (datos globales).
/// Sin esto, Riverpod no funciona.
void main() async {
  // 1. Asegurar que Flutter esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Hive para caché local
  await Hive.initFlutter();

  // 2. Configurar orientación (solo vertical por ahora)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 3. Configurar barras del sistema con la paleta de la app
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.darkBackground,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.darkBackground,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: AppColors.darkBackground,
    ),
  );
  runApp(const ProviderScope(child: App()));
}
