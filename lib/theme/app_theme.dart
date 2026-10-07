import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Visual de estágio/amp: carvão profundo com âmbar (sem purple AI default).
class AppTheme {
  const AppTheme._();

  static const ink = Color(0xFF12100E);
  static const panel = Color(0xFF1C1814);
  static const line = Color(0xFF3A322A);
  static const amber = Color(0xFFE8A54B);
  static const amberSoft = Color(0xFFFFD59A);
  static const sage = Color(0xFF7CB87A);
  static const rust = Color(0xFFD4674A);
  static const muted = Color(0xFFA89A88);

  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: const ColorScheme.dark(
        primary: amber,
        secondary: sage,
        surface: panel,
        error: rust,
        onPrimary: ink,
        onSurface: amberSoft,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
        bodyColor: amberSoft,
        displayColor: amberSoft,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.bebasNeue(
          fontSize: 28,
          letterSpacing: 2,
          color: amberSoft,
        ),
      ),
    );
  }
}
