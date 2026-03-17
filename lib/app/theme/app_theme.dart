import 'package:flutter/material.dart';

abstract final class AppTheme {
  AppTheme._();

  // Palette proche du style "LinkedIn soft"
  static const Color primary = Color(0xFF0A66C2);
  static const Color background = Color(0xFFF5F8FE);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color text = Color(0xFF0F172A);
  static const Color subtext = Color(0xFF64748B);

  static const Color outline = Color(0xFFE6EDF7);

  static ThemeData light() {
    final cs = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
      secondary: primary,
      onSecondary: Colors.white,
      error: const Color(0xFFEF4444),
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: const Color(0xFFF0F5FF),
      onSurfaceVariant: subtext,
      outline: outline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: background,

      // Texte
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        titleMedium: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        bodyMedium: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, height: 1.25),
        bodySmall: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),

      // AppBar soft (fond = background, pas d'ombre)
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: text,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
        iconTheme: const IconThemeData(color: text),
      ),

      // Dividers
      dividerTheme: DividerThemeData(
        color: outline.withOpacity(.9),
        thickness: 1,
        space: 1,
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF0F5FF),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w700),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),

      // Boutons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),

      // Tonal buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: const Color(0xFFE8F1FB),
          foregroundColor: primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      // NavigationBar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        indicatorColor: primary.withOpacity(.12),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : subtext,
          );
        }),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF0F5FF),
        selectedColor: primary.withOpacity(.12),
        labelStyle: const TextStyle(fontWeight: FontWeight.w800),
        secondaryLabelStyle: const TextStyle(fontWeight: FontWeight.w900),
        shape: StadiumBorder(side: BorderSide(color: outline.withOpacity(.9))),
      ),
    );
  }
}