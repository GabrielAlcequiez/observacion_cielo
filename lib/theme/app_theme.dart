import 'package:flutter/material.dart';

/// Temas de la app: noche (por defecto) y día. Material 3, paleta sobria.
class AppTheme {
  AppTheme._();

  static const Color medianoche = Color(0xFF0B1026);
  static const Color superficieNoche = Color(0xFF151B3B);
  static const Color ambar = Color(0xFFF5C26B);
  static const Color lavanda = Color(0xFF9FA8DA);

  static const Color celeste = Color(0xFFF3F7FC);
  static const Color azulCielo = Color(0xFF2F6FB0);

  static final ColorScheme _esquemaNoche = const ColorScheme(
    brightness: Brightness.dark,
    primary: ambar,
    onPrimary: Color(0xFF241800),
    secondary: lavanda,
    onSecondary: Color(0xFF0B1026),
    tertiary: Color(0xFF80CBC4),
    onTertiary: Color(0xFF00201D),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF3B0A06),
    surface: medianoche,
    onSurface: Color(0xFFE6E9F7),
    onSurfaceVariant: Color(0xFFA9B0D0),
    surfaceContainerLow: Color(0xFF10163A),
    surfaceContainer: superficieNoche,
    surfaceContainerHigh: Color(0xFF1B2247),
    surfaceContainerHighest: Color(0xFF232B55),
    outline: Color(0xFF4A5380),
    outlineVariant: Color(0xFF2B3262),
  );

  static final ColorScheme _esquemaDia = const ColorScheme(
    brightness: Brightness.light,
    primary: azulCielo,
    onPrimary: Colors.white,
    secondary: Color(0xFF5C6BC0),
    onSecondary: Colors.white,
    tertiary: Color(0xFFB7791F),
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: celeste,
    onSurface: Color(0xFF14213D),
    onSurfaceVariant: Color(0xFF506080),
    surfaceContainerLow: Color(0xFFEAF1FA),
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Color(0xFFE3ECF7),
    surfaceContainerHighest: Color(0xFFDCE6F3),
    outline: Color(0xFF8FA0BD),
    outlineVariant: Color(0xFFD0DAE9),
  );

  static ThemeData get noche => _construir(_esquemaNoche);
  static ThemeData get dia => _construir(_esquemaDia);

  static ThemeData _construir(ColorScheme c) {
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: c.outlineVariant),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: c,
      scaffoldBackgroundColor: c.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: c.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: forma,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surfaceContainerLow,
        indicatorColor: c.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 12, color: c.onSurface),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceContainer,
        selectedColor: c.primary.withValues(alpha: 0.22),
        side: BorderSide(color: c.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(color: c.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: c.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
