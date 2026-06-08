import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/bottom_nav_shell.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/products/presentation/screens/products_screen.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/products/presentation/screens/add_edit_product_screen.dart';
import '../../features/news/presentation/screens/news_screen.dart';
import '../../features/news/presentation/screens/article_detail_screen.dart';
import '../../features/news/data/article_model.dart';
import '../../features/places/presentation/screens/places_screen.dart';
import '../../features/places/presentation/screens/place_detail_screen.dart';
import '../../features/places/data/place_model.dart';
import '../../features/sensors/presentation/screens/games_hub_screen.dart';
import '../../features/sensors/presentation/screens/level_game_screen.dart';
import '../../features/sensors/presentation/screens/dice_game_screen.dart';
import '../../features/sensors/presentation/screens/maze_game_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';

/// 🧭 AppRouter — Todas las rutas de la app
///
/// ¿QUÉ ES GoRouter?
/// GoRouter es un sistema de navegación declarativo. En vez de
/// Navigator.push(context, MaterialPageRoute(...)) por todo lado,
/// defines todas tus rutas en UN solo lugar, como URLs:
///
///   /splash        ← pantalla de carga
///   /onboarding    ← primera vez
///   /login         ← inicio de sesión
///   /register      ← registro
///   /forgot-password ← recuperar contraseña
///   /home
///   /products
///   /products/:id  ← id dinámico (ej: /products/abc123)
///   /news
///   /places
///   /games
///
/// ¿QUÉ ES ShellRoute?
/// ShellRoute es una ruta "contenedora" que envuelve otras rutas.
/// En nuestro caso, el BottomNavigationBar es un Shell que contiene
/// las 5 secciones principales. Así el bottom nav persiste al
/// navegar entre tabs sin reconstruirse.
class AppRouter {
  AppRouter._();

  // Keys para mantener el estado de cada tab
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  /// Nombres de rutas (para navegar con nombre en vez de path)
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String products = '/products';
  static const String productDetail = '/products/:id';
  static const String addProduct = '/products/add';
  static const String news = '/news';
  static const String articleDetail = '/news/:id';
  static const String places = '/places';
  static const String placeDetail = '/places/:id';
  static const String games = '/games';
  static const String levelGame = '/games/level';
  static const String diceGame = '/games/dice';
  static const String mazeGame = '/games/maze';
  static const String settings = '/settings';

  /// Configuración del router
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splash, // Comienza en Splash (Fase 2)
    debugLogDiagnostics: false,

    routes: [
      // ════════════════════════════════════════
      // RUTAS DE AUTH (sin bottom nav)
      // ════════════════════════════════════════
      // Estas pantallas se abren a pantalla completa

      // Splash — pantalla de carga inicial
      GoRoute(path: splash, builder: (context, state) => const SplashScreen()),

      // Onboarding — primera vez
      GoRoute(
        path: onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Login — inicio de sesión
      GoRoute(path: login, builder: (context, state) => const LoginScreen()),

      // Register — registro (se abre con push, permite volver)
      GoRoute(
        path: register,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const RegisterScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                  ),
              child: child,
            );
          },
        ),
      ),

      // Forgot Password — recuperar contraseña
      GoRoute(
        path: forgotPassword,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const ForgotPasswordScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                  ),
              child: child,
            );
          },
        ),
      ),

      // ════════════════════════════════════════
      // SHELL ROUTE — Bottom Navigation Bar
      // ════════════════════════════════════════
      // Todas las rutas dentro del ShellRoute comparten
      // el BottomNavigationBar
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return BottomNavShell(child: child);
        },
        routes: [
          // Tab 1: Inicio
          GoRoute(
            path: home,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),

          // Tab 2: Productos
          GoRoute(
            path: products,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProductsScreen()),
          ),

          // Tab 3: Noticias
          GoRoute(
            path: news,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: NewsScreen()),
          ),

          // Tab 4: Lugares
          GoRoute(
            path: places,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PlacesScreen()),
          ),

          // Tab 5: Juegos
          GoRoute(
            path: games,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: GamesHubScreen()),
          ),
        ],
      ),

      // ════════════════════════════════════════
      // RUTAS FUERA DEL SHELL (sin bottom nav)
      // ════════════════════════════════════════
      // Estas pantallas se abren a pantalla completa,
      // sin el bottom navigation bar

      // Fase 3 — Detalle de producto
      GoRoute(
        path: addProduct,
        pageBuilder: (context, state) {
          final editId = state.uri.queryParameters['editId'];
          return CustomTransitionPage(
            child: AddEditProductScreen(editId: editId),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0, 1),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),

      // Fase 3 — Agregar / Editar producto
      GoRoute(
        path: productDetail,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomTransitionPage(
            child: ProductDetailScreen(productId: id),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),

      // Fase 4 — Agregar ruta de detalle de artículo
      GoRoute(
        path: articleDetail,
        pageBuilder: (context, state) {
          final article = state.extra;
          return CustomTransitionPage(
            child: article is Article
                ? ArticleDetailScreen(article: article)
                : const _RouteFallbackScreen(
                    title: 'Noticia no cargada',
                    message:
                        'Vuelve a Noticias y abre el articulo desde la lista.',
                    destination: news,
                  ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),

      // Fase 5 — Agregar ruta de detalle de lugar
      GoRoute(
        path: placeDetail,
        pageBuilder: (context, state) {
          final place = state.extra;
          return CustomTransitionPage(
            child: place is Place
                ? PlaceDetailScreen(place: place)
                : const _RouteFallbackScreen(
                    title: 'Sucursal no cargada',
                    message:
                        'Vuelve a Sucursales y abre el local desde la lista.',
                    destination: places,
                  ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          ),
                        ),
                    child: child,
                  );
                },
          );
        },
      ),
      // Fase 6 — Juegos
      GoRoute(
        path: levelGame,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const LevelGameScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                  ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: diceGame,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const DiceGameScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                  ),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: mazeGame,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const MazeGameScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                  ),
              child: child,
            );
          },
        ),
      ),
    ],

    // Manejo de errores — cuando la ruta no existe
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(home),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RouteFallbackScreen extends StatelessWidget {
  final String title;
  final String message;
  final String destination;

  const _RouteFallbackScreen({
    required this.title,
    required this.message,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline_rounded, size: 64),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(destination),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
