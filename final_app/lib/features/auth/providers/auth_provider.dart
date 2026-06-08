import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// 🔐 AuthProvider — Estado de autenticación de la app
///
/// ¿QUÉ HACE ESTO?
/// Controla si el usuario está logueado o no, y gestiona
/// el flujo: Splash → Onboarding → Login → Home.
///
/// Usa StateNotifier de Riverpod para manejar el estado
/// de forma reactiva. Cualquier widget que haga ref.watch(authProvider)
/// se reconstruirá automáticamente cuando el estado cambie.
///
/// Por ahora es SIMULADO (sin backend). En una fase futura
/// se conectará con Firebase Auth o un API real.

/// Estados posibles de autenticación
enum AuthStatus {
  /// Estado inicial — aún no se ha verificado
  initial,

  /// No autenticado — necesita login
  unauthenticated,

  /// Autenticado — puede acceder a la app
  authenticated,

  /// Cargando — procesando login/register
  loading,
}

/// Modelo del estado de auth
class AuthState {
  final AuthStatus status;
  final String? userName;
  final String? userEmail;
  final String? errorMessage;
  final bool isFirstLaunch;

  const AuthState({
    this.status = AuthStatus.initial,
    this.userName,
    this.userEmail,
    this.errorMessage,
    this.isFirstLaunch = true,
  });

  /// Crear copia con cambios parciales
  AuthState copyWith({
    AuthStatus? status,
    String? userName,
    String? userEmail,
    String? errorMessage,
    bool? isFirstLaunch,
  }) {
    return AuthState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      errorMessage: errorMessage,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
    );
  }
}

/// Notifier que controla los cambios de estado
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  bool _googleSignInReady = false;

  /// Verificar estado inicial (llamado desde Splash)
  /// Simula un delay de carga y luego decide a dónde ir
  Future<void> checkAuthStatus() async {
    // Simular carga (lectura de token, etc.)
    await Future.delayed(const Duration(milliseconds: 2500));

    // Por ahora siempre será "no autenticado" y "primera vez"
    // En el futuro aquí leeremos SharedPreferences/SecureStorage
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      isFirstLaunch: true,
    );
  }

  /// Marcar onboarding como completado
  void completeOnboarding() {
    state = state.copyWith(isFirstLaunch: false);
  }

  /// Iniciar sesión (simulado)
  Future<bool> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    // Simular llamada al servidor
    await Future.delayed(const Duration(milliseconds: 1500));

    // Validación simulada: cualquier email + contraseña >= 6 chars
    if (email.isNotEmpty && password.length >= 6) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        userEmail: email,
        userName: email.split('@').first,
      );
      return true;
    } else {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Credenciales incorrectas',
      );
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    try {
      await _ensureFirebaseInitialized();

      final userCredential = kIsWeb
          ? await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider())
          : await _signInWithGoogleOnMobile();
      final user = userCredential.user;

      if (user == null) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: 'No se pudo obtener el usuario de Google.',
        );
        return false;
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        userName: user.displayName ?? user.email?.split('@').first ?? 'Google',
        userEmail: user.email,
      );
      return true;
    } on FirebaseException catch (error) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _firebaseErrorMessage(error),
      );
      return false;
    } on GoogleSignInException catch (error) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: error.code == GoogleSignInExceptionCode.canceled
            ? 'Inicio con Google cancelado.'
            : 'No se pudo iniciar sesion con Google: ${error.description ?? error.code.name}',
      );
      return false;
    } catch (error) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage:
            'Configura Firebase y Google Sign-In antes de usar este boton.',
      );
      return false;
    }
  }

  Future<UserCredential> _signInWithGoogleOnMobile() async {
    await _ensureGoogleSignInInitialized();

    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw FirebaseException(
        plugin: 'google_sign_in',
        code: 'missing-id-token',
        message:
            'Falta el Web client ID. Usa google-services.json o GOOGLE_WEB_CLIENT_ID.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> _ensureFirebaseInitialized() async {
    if (Firebase.apps.isNotEmpty) return;
    await Firebase.initializeApp();
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInReady) return;

    const webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
    await GoogleSignIn.instance.initialize(
      serverClientId: webClientId.isEmpty ? null : webClientId,
    );
    _googleSignInReady = true;
  }

  String _firebaseErrorMessage(FirebaseException error) {
    return switch (error.code) {
      'missing-id-token' => error.message ??
          'Falta el Web client ID para completar Google Sign-In.',
      'network-request-failed' =>
        'No hay conexion para iniciar sesion con Google.',
      'account-exists-with-different-credential' =>
        'Ese correo ya existe con otro metodo de acceso.',
      'invalid-credential' =>
        'La credencial de Google no es valida para este proyecto.',
      _ => error.message ??
          'No se pudo iniciar sesion con Google. Revisa Firebase.',
    };
  }

  /// Registrar usuario (simulado)
  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    // Simular llamada al servidor
    await Future.delayed(const Duration(milliseconds: 1500));

    // Siempre exitoso en simulación
    state = state.copyWith(
      status: AuthStatus.authenticated,
      userName: name,
      userEmail: email,
    );
    return true;
  }

  /// Cerrar sesión
  void logout() {
    try {
      FirebaseAuth.instance.signOut();
      if (!kIsWeb && _googleSignInReady) {
        GoogleSignIn.instance.signOut();
      }
    } catch (_) {}

    state = const AuthState(
      status: AuthStatus.unauthenticated,
      isFirstLaunch: false,
    );
  }

  /// Limpiar error
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider global de autenticación
/// Cualquier widget puede acceder con: ref.watch(authProvider)
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
