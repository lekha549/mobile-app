import 'package:flutter/material.dart';

/// Premium Brown & Cream Material 3 theme configuration for Stocka.
class AppTheme {
  AppTheme._();

  // Brand Palette: Espresso Brown & Warm Cream
  static const Color espressoBrown = Color(0xFF3E2723);
  static const Color walnutBrown = Color(0xFF5D4037);
  static const Color warmCaramel = Color(0xFFC58B43);
  static const Color creamBackground = Color(0xFFFBF8F3);
  static const Color creamSurface = Color(0xFFF3ECE1);
  static const Color creamBorder = Color(0xFFE5DACB);
  static const Color darkEspressoSurface = Color(0xFF1E1715);
  static const Color darkWalnutCard = Color(0xFF2A201D);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: walnutBrown,
      brightness: Brightness.light,
      primary: espressoBrown,
      onPrimary: creamBackground,
      secondary: warmCaramel,
      onSecondary: espressoBrown,
      surface: creamBackground,
      onSurface: espressoBrown,
      surfaceContainerHighest: creamSurface,
      outlineVariant: creamBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: creamBackground,
      textTheme: _buildTextTheme(ThemeData.light().textTheme, espressoBrown),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: creamBackground,
        foregroundColor: espressoBrown,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: creamBorder, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: creamSurface,
        selectedColor: espressoBrown,
        labelStyle: const TextStyle(
          color: espressoBrown,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: creamBackground,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        side: const BorderSide(color: creamBorder),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: espressoBrown,
        foregroundColor: creamBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: creamBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: creamBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: walnutBrown, width: 1.5),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: warmCaramel,
      brightness: Brightness.dark,
      primary: warmCaramel,
      onPrimary: espressoBrown,
      surface: darkEspressoSurface,
      onSurface: creamBackground,
      surfaceContainerHighest: darkWalnutCard,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkEspressoSurface,
      textTheme: _buildTextTheme(ThemeData.dark().textTheme, creamBackground),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: darkEspressoSurface,
        foregroundColor: creamBackground,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: darkWalnutCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: warmCaramel.withValues(alpha: 0.2)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkWalnutCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: warmCaramel, width: 1.5),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base, Color textColor) {
    return base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(
        color: textColor,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: textColor,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: textColor,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: textColor,
        height: 1.4,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }
}
