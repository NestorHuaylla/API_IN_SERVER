/// 📝 AppStrings — Todos los textos de la app centralizados
///
/// ¿POR QUÉ ESTO ES IMPORTANTE?
/// 1. Si quieres cambiar un texto, lo cambias en UN solo lugar
/// 2. Evitas errores de escritura (typos)
/// 3. Facilita la traducción a otros idiomas (i18n)
class AppStrings {
  AppStrings._();

  // ══════════════════════════════════════════
  // APP GENERAL
  // ══════════════════════════════════════════

  static const String appName = 'ShoeStore Manager';
  static const String appTagline = 'Gestión inteligente de inventario';

  // ══════════════════════════════════════════
  // NAVEGACIÓN (Bottom Navigation Bar)
  // ══════════════════════════════════════════

  static const String navHome = 'Inicio';
  static const String navProducts = 'Productos';
  static const String navNews = 'Noticias';
  static const String navPlaces = 'Lugares';
  static const String navGames = 'Juegos';

  // ══════════════════════════════════════════
  // ONBOARDING
  // ══════════════════════════════════════════

  static const String onboardingTitle1 = 'Gestiona tu Inventario';
  static const String onboardingDesc1 =
      'Controla productos, stock y proveedores desde la palma de tu mano. Todo organizado y al instante.';
  static const String onboardingTitle2 = 'Mantente Informado';
  static const String onboardingDesc2 =
      'Recibe noticias del sector, explora lugares desde tu ubicacion y toma decisiones con datos reales.';
  static const String onboardingTitle3 = 'Juega con Sensores';
  static const String onboardingDesc3 =
      'Explora mini-juegos que usan el acelerómetro, giroscopio y más sensores de tu dispositivo.';
  static const String onboardingNext = 'Siguiente';
  static const String onboardingSkip = 'Saltar';
  static const String onboardingStart = 'Comenzar';

  // ══════════════════════════════════════════
  // AUTH
  // ══════════════════════════════════════════

  static const String login = 'Iniciar Sesión';
  static const String register = 'Registrarse';
  static const String forgotPassword = '¿Olvidaste tu contraseña?';
  static const String email = 'Correo electrónico';
  static const String password = 'Contraseña';
  static const String confirmPassword = 'Confirmar contraseña';
  static const String fullName = 'Nombre completo';
  static const String phone = 'Teléfono';
  static const String loginWithGoogle = 'Continuar con Google';
  static const String noAccount = '¿No tienes cuenta?';
  static const String hasAccount = '¿Ya tienes cuenta?';
  static const String resetPassword = 'Restablecer contraseña';
  static const String sendResetEmail = 'Enviar enlace de recuperación';

  // ══════════════════════════════════════════
  // PRODUCTOS
  // ══════════════════════════════════════════

  static const String products = 'Productos';
  static const String addProduct = 'Agregar Producto';
  static const String editProduct = 'Editar Producto';
  static const String deleteProduct = 'Eliminar Producto';
  static const String productName = 'Nombre del producto';
  static const String productPrice = 'Precio';
  static const String productStock = 'Stock';
  static const String productDescription = 'Descripción';
  static const String brand = 'Marca';
  static const String size = 'Talla';
  static const String color = 'Color';
  static const String gender = 'Género';
  static const String supplier = 'Proveedor';
  static const String stockLow = '¡Stock bajo!';
  static const String stockOk = 'Stock disponible';

  // ══════════════════════════════════════════
  // NOTICIAS
  // ══════════════════════════════════════════

  static const String news = 'Noticias';
  static const String readMore = 'Leer más';
  static const String newsSource = 'Fuente';
  static const String newsCategories = 'Categorías';

  // ══════════════════════════════════════════
  // LUGARES
  // ══════════════════════════════════════════

  static const String places = 'Sucursales';
  static const String viewOnMap = 'Ver en mapa';
  static const String getDirections = 'Cómo llegar';
  static const String coordinates = 'Coordenadas';

  // ══════════════════════════════════════════
  // JUEGOS / SENSORES
  // ══════════════════════════════════════════

  static const String games = 'Mini-Juegos';
  static const String sensorDashboard = 'Dashboard de Sensores';
  static const String highScore = 'Mejor puntaje';
  static const String playAgain = 'Jugar de nuevo';
  static const String gameOver = '¡Fin del juego!';

  // ══════════════════════════════════════════
  // ESTADOS Y MENSAJES
  // ══════════════════════════════════════════

  static const String loading = 'Cargando...';
  static const String error = 'Algo salió mal';
  static const String retry = 'Reintentar';
  static const String noData = 'No hay datos';
  static const String noInternet = 'Sin conexión a internet';
  static const String success = '¡Operación exitosa!';
  static const String confirm = 'Confirmar';
  static const String cancel = 'Cancelar';
  static const String delete = 'Eliminar';
  static const String save = 'Guardar';
  static const String search = 'Buscar...';
  static const String filters = 'Filtros';
  static const String settings = 'Configuración';
  static const String logout = 'Cerrar sesión';
  static const String darkMode = 'Modo oscuro';
  static const String lightMode = 'Modo claro';
}
