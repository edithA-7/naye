import 'package:flutter/material.dart';

class StarshotTheme {
  // 🎨 COLORES BASE
  static const Color primary = Color.fromARGB(255, 159, 129, 211); // morado fuerte
  static const Color primaryDark = Color(0xFF4C1D95); // morado oscuro
  static const Color accent = Color(0xFFD946EF); // lila brillante
  static const Color background = Color(0xFFF5F3FF); // fondo claro
  static const Color textDark = Color(0xFF1F2937);
  static const Color iosAccent = Color(0xFFF05A7E);
  static const Color iosAccentSoft = Color(0xFFF7A26B);
  static const Color iosGradientTop = Color(0xFFF8F1F4);
  static const Color iosGradientBottom = Color(0xFFFFF2E6);

  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,

      // 🌈 COLORES GENERALES
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: accent,
        surface: background,
      ),

      scaffoldBackgroundColor: background,

      // 🟪 APPBAR
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),

      // 🔘 BOTONES
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
      ),

      // 🧾 INPUTS
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: primaryDark),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),

      // 🃏 TARJETAS (ARREGLADO)
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 4,
        margin: EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),

      // ⭐ ICONOS
      iconTheme: const IconThemeData(color: primary),

      // ✍️ TEXTOS
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: textDark),
      ),
    );
  }
}
