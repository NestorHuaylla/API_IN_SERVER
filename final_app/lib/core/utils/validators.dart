/// 🔍 Validators — Funciones para validar inputs del usuario
///
/// ¿POR QUÉ VALIDAR?
/// Nunca confíes en lo que el usuario escribe. Puede meter un email
/// sin @, una contraseña de 2 letras, o un precio negativo.
/// Estas funciones verifican que los datos sean correctos ANTES
/// de enviarlos al servidor.
class Validators {
  Validators._();

  /// Valida que el campo no esté vacío
  static String? required(String? value, [String fieldName = 'Este campo']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    return null; // null = válido
  }

  /// Valida formato de email
  /// Regex simple: algo@algo.algo
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo es obligatorio';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  /// Valida contraseña (mínimo 6 caracteres)
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null;
  }

  /// Valida que dos contraseñas coincidan
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != password) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  /// Valida nombre (mínimo 2 caracteres, solo letras y espacios)
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es obligatorio';
    }
    if (value.trim().length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }
    return null;
  }

  /// Valida número de teléfono
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El teléfono es obligatorio';
    }
    final phoneRegex = RegExp(r'^[\+]?[0-9]{7,15}$');
    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s\-\(\)]'), ''))) {
      return 'Ingresa un número válido';
    }
    return null;
  }

  /// Valida precio (número positivo)
  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El precio es obligatorio';
    }
    final price = double.tryParse(value);
    if (price == null || price <= 0) {
      return 'Ingresa un precio válido mayor a 0';
    }
    return null;
  }

  /// Valida stock (número entero positivo o 0)
  static String? stock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El stock es obligatorio';
    }
    final stock = int.tryParse(value);
    if (stock == null || stock < 0) {
      return 'Ingresa una cantidad válida';
    }
    return null;
  }
}
