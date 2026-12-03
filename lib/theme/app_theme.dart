// Cuentalia - Identidad visual
// Colores pastel cálidos tipo libro infantil tradicional, sin neones.
import 'package:flutter/material.dart';

class AppColors {
  static const crema = Color(0xFFFFF8E7);
  static const papel = Color(0xFFFFFBF0);
  static const amarilloMantequilla = Color(0xFFFFE9A8);
  static const verdeMenta = Color(0xFFBFE8D5);
  static const rosa = Color(0xFFFFD6E0);
  static const celeste = Color(0xFFCFE8FF);
  static const lavanda = Color(0xFFE3D9FF);
  static const marronTexto = Color(0xFF5A4632);
  static const marronSuave = Color(0xFF8A6F52);
  static const dorado = Color(0xFFD9A441);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.amarilloMantequilla,
        primary: AppColors.dorado,
        secondary: AppColors.verdeMenta,
        surface: AppColors.papel,
      ),
      scaffoldBackgroundColor: AppColors.crema,
      fontFamily: 'Roboto',
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.crema,
        foregroundColor: AppColors.marronTexto,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: AppColors.papel,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dorado,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
