class Validators {
  static String? requiredField(String? v) {
    if (v == null || v.trim().isEmpty) return "Campo obligatorio";
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return "Campo obligatorio";
    final value = v.trim();
    final ok = RegExp(r"^[\w\.\-]+@([\w\-]+\.)+[A-Za-z]{2,}$").hasMatch(value);
    if (!ok) return "Correo inválido";
    return null;
  }

  static String? cedula10(String? v) {
    if (v == null || v.trim().isEmpty) return "Campo obligatorio";
    final value = v.trim();
    if (!RegExp(r"^\d{10}$").hasMatch(value)) return "Cédula debe tener 10 dígitos";
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return "Campo obligatorio";
    final value = v.trim();
    if (!RegExp(r"^\d{9,10}$").hasMatch(value)) return "Teléfono inválido";
    return null;
  }

  static String? passwordStrong(String? v) {
    if (v == null || v.trim().isEmpty) return "Campo obligatorio";
    final value = v.trim();
    if (value.length < 8) return "Mínimo 8 caracteres";
    final hasUpper = RegExp(r"[A-Z]").hasMatch(value);
    final hasLower = RegExp(r"[a-z]").hasMatch(value);
    final hasNumber = RegExp(r"\d").hasMatch(value);
    if (!hasUpper || !hasLower || !hasNumber) {
      return "Debe tener mayúscula, minúscula y número";
    }
    return null;
  }
}
