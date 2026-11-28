import 'package:flutter/material.dart';

class AppTheme {
  static const Color woodPrimary = Color(0xFF8D5B4C);
  static const Color woodDark = Color(0xFF4A2E1B);
  static const Color woodLight = Color(0xFFD7CCC8);
  static const Color amberAccent = Color(0xFFD4A373);
  static const Color backgroundCream = Color(0xFFFDFBF7);
  static const Color surfaceCard = Color(0xFFFFFFFF);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundCream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: woodPrimary,
        primary: woodPrimary,
        secondary: amberAccent,
        surface: surfaceCard,
        onSurface: woodDark,
      ),
      fontFamily: 'Roboto', // Fallback, Arabic system fonts used naturally
      appBarTheme: const AppBarTheme(
        backgroundColor: woodDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: woodPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }
}
